defmodule Prism.Generator.SchemaTest do
  use ExUnit.Case, async: true

  @faces ~s([[file: "F", weights: {200, 900}, style: :normal]])
  @scale "[reading: 400, strong: 700]"

  # The emphases and a family :f, on one line; an option set to nil is left out.
  defp family(opts \\ []) do
    [
      doc: ~s("F"),
      web: ~s([name: "F", fallback: "serif", faces: #{@faces}, scale: #{@scale}]),
      ios: "{:system, scale: #{@scale}}",
      android: "{:system, scale: #{@scale}}"
    ]
    |> Keyword.merge(opts)
    |> Enum.reject(fn {_, v} -> is_nil(v) end)
    |> Enum.map_join(", ", fn {k, v} -> "#{k}: #{v}" end)
    |> then(&"  emphases [:reading, :strong]; family :f, #{&1}")
  end

  defp compile(body) do
    module = "Design#{System.unique_integer([:positive])}"

    Code.compile_string(
      "defmodule #{module} do\n  use Prism.Generator.Schema\n#{body}\nend\n",
      "design.ex"
    )
  end

  defp assert_compile_error(body, message, line) do
    error = assert_raise CompileError, fn -> compile(body) end
    assert Exception.message(error) =~ message
    assert error.line == line
  end

  test "the tokens compile into plain data" do
    %{tokens: tokens, web: web, file: file} = Prism.Generator.ExampleDesign.__schema__()
    assert file == "test/support/example_design.ex"
    assert %{kind: :color, name: :accent, value: "#1A73E8", group: "Brand"} in tokens
    assert %{kind: :color, name: :link, value: :accent, group: "Brand"} in tokens
    assert %{prefix: "acme", fonts_url: "../fonts", line_clamps: 2} = web
  end

  test "a name that isn't a snake_case atom fails" do
    assert_compile_error(~s(  color :Primary, "#1A73E8"), "name must be a snake_case atom", 3)
  end

  test "a duplicate fails at the second one" do
    assert_compile_error(
      ~s(  color :primary, "#1A73E8"\n  color :primary, "#1A73E8"),
      "color :primary is defined twice",
      4
    )
  end

  test "an unknown option fails and names it" do
    assert_compile_error(
      ~s(  shadow :card, [y: 5, color: {:black, 0.1}], deprecatd: true),
      "unknown option :deprecatd",
      3
    )
  end

  test "colors are upper-case #RRGGBB" do
    assert_compile_error(~s(  color :primary, "#1a73e8"), "write colors as #RRGGBB", 3)
  end

  test "an alias of an unknown color fails" do
    assert_compile_error("  color :x, :nope", "alias of unknown color :nope", 3)
  end

  test "a color's dark value is a color, and is kept as data" do
    assert_compile_error(
      ~s(  color :ink, "#111111", dark: :nope),
      "dark: alias of unknown color :nope",
      3
    )

    assert_compile_error(
      ~s(  color :ink, "#111111", dark: "#eeeeee"),
      "dark: write colors as #RRGGBB",
      3
    )

    [{module, _}] =
      compile(~s(  color :grey_90, "#E2E2E2"\n  color :ink, "#111111", dark: :grey_90))

    assert %{name: :ink, value: "#111111", dark: :grey_90} = List.last(module.__schema__().tokens)
  end

  test "a shadow color must be a color" do
    assert_compile_error(
      "  shadow :card, y: 5, color: {:ink, 0.1}",
      "shadow color :ink is not a color",
      3
    )
  end

  test "a font of an unknown family fails" do
    assert_compile_error(
      family() <> "\n  font :button, :display, :strong",
      "unknown family :display",
      4
    )
  end

  test "a font names one of the emphases, not a weight" do
    compile(family() <> ~s(\n  font :b, :f, :reading\n  font :c, :f, :strong))

    for emphasis <- ["700", ":bold", ~s("strong")] do
      assert_compile_error(
        family() <> ~s(\n  font :b, :f, #{emphasis}),
        "font :b: unknown emphasis #{emphasis}",
        4
      )
    end
  end

  test "a font's italic is a boolean" do
    compile(family() <> "\n  font :code, :f, :reading, italic: false")

    assert_compile_error(
      family() <> ~s(\n  font :code, :f, :reading, italic: "yes"),
      "italic is a boolean",
      4
    )
  end

  # A font is monospaced when its family is, so every platform draws the family's fonts alike.
  test "monospaced is a family's boolean, not a font's" do
    compile(family(monospaced: "true") <> "\n  font :code, :f, :reading")
    assert_compile_error(family(monospaced: ~s("yes")), "monospaced is a boolean", 3)

    assert_compile_error(
      family() <> "\n  font :code, :f, :reading, monospaced: true",
      "font :code: unknown option :monospaced",
      4
    )
  end

  # The web's only system font is its monospaced one (ui-monospace and its stack).
  test "the web binds only a monospaced family to the system font" do
    compile(family(monospaced: "true", web: "{:system, scale: #{@scale}}"))

    assert_compile_error(
      family(web: "{:system, scale: #{@scale}}"),
      "family :f: web: the web's system font is only its monospaced one; name a font",
      3
    )

    assert_compile_error(
      family(monospaced: "true", web: "{:system, []}"),
      "family :f: web: is {:system, scale:",
      3
    )
  end

  # A family is `font` and one member per emphasis in Swift: `font` would be declared twice.
  test "an emphasis can't be named font" do
    assert_compile_error(
      "  emphases [:reading, :font]",
      "emphasis :font: the name is taken: a family's font is `font` in the Swift target",
      3
    )
  end

  test "the emphases come before the families, which give each one a weight in order" do
    assert_compile_error(
      "  family :f, " <> (family() |> String.split("family :f, ") |> List.last()),
      "family :f: declare the emphases before it",
      3
    )

    assert_compile_error(
      family() <> "\n  emphases [:loud]",
      "emphasis :loud: declare the emphases before the families",
      4
    )

    for {scale, message} <- [
          {"[reading: 400]", "scale: gives every emphasis in order (:reading, :strong)"},
          {"[strong: 700, reading: 400]", "scale: gives every emphasis in order"},
          {"[reading: 400, strong: 700, loud: 900]", "scale: gives every emphasis in order"},
          {"[reading: 450, strong: 700]", "scale: each weight is one of 100, 200, …, 1000"},
          {"[reading: 400, strong: 1100]", "scale: each weight is one of 100, 200, …, 1000"},
          {"[reading: 700, strong: 400]",
           "scale: an emphasis's weight is never lighter than the one before it"}
        ] do
      assert_compile_error(
        family(ios: "{:system, scale: #{scale}}"),
        "family :f: ios: #{message}",
        3
      )

      assert_compile_error(
        family(web: ~s([name: "F", fallback: "serif", faces: #{@faces}, scale: #{scale}])),
        "family :f: web: #{message}",
        3
      )
    end

    # Two emphases may share a weight, as SF Pro gives data and supporting one.
    compile(family(ios: "{:system, scale: [reading: 400, strong: 400]}"))
  end

  test "an emphasis's weight is the family's on that platform" do
    [{module, _}] =
      compile(
        family(
          ios: "{:system, scale: [reading: 400, strong: 600]}",
          android: ~s([name: "Brand", faces: #{@faces}, scale: [reading: 300, strong: 800]])
        )
      )

    [_reading, _strong, family] = module.__schema__().tokens

    assert for(p <- [:web, :ios, :android], do: Prism.Generator.Schema.weight(family, p, :strong)) ==
             [700, 600, 800]

    assert Prism.Generator.Schema.weight(family, :ios, :reading) == 400
  end

  test "a typography is a font and a text size, by name" do
    %{tokens: tokens} = Prism.Generator.ExampleDesign.__schema__()
    assert %{kind: :typography, name: :note, font: :hint, text: :body, group: nil} in tokens
  end

  # A family :f, a font :b and a text size :t, so a typography on line 6 can name them.
  defp typography(opts),
    do: family() <> "\n  font :b, :f, :strong\n  text :t, 16, 20\n  typography :x, #{opts}"

  test "a typography names a font and a text size" do
    compile(typography("font: :b, text: :t"))
    assert_compile_error(typography("text: :t"), "typography :x: missing font:", 6)
    assert_compile_error(typography("font: :b"), "typography :x: missing text:", 6)

    assert_compile_error(
      typography("font: :b, text: :t, weight: 300"),
      "typography :x: unknown option :weight",
      6
    )
  end

  test "a typography's font and text size must exist, with that kind" do
    assert_compile_error(typography("font: :nope, text: :t"), "unknown font :nope", 6)
    assert_compile_error(typography("font: :b, text: :nope"), "unknown text :nope", 6)
    # Each reference is looked up in its own list: :t is a text size, not a font.
    assert_compile_error(typography("font: :t, text: :t"), "unknown font :t", 6)
    assert_compile_error(typography("font: :b, text: :b"), "unknown text :b", 6)
  end

  test "a typography comes after the font and text size it names" do
    assert_compile_error(
      family() <>
        "\n  typography :x, font: :b, text: :t\n  font :b, :f, :strong\n  text :t, 16, 20",
      "typography :x: unknown font :b",
      4
    )
  end

  test "a typography is defined once, but may share its name with a font and a text size" do
    compile(
      family() <>
        "\n  font :x, :f, :strong\n  text :x, 16, 20\n  typography :x, font: :x, text: :x"
    )

    assert_compile_error(
      typography("font: :b, text: :t") <> "\n  typography :x, font: :b, text: :t",
      "typography :x is defined twice",
      7
    )
  end

  test "a family needs a doc and a web fallback" do
    assert_compile_error(family(doc: nil), "family :f: doc: must be a one-line string", 3)

    assert_compile_error(
      family(web: ~s([name: "F", fallback: 42, faces: #{@faces}, scale: #{@scale}])),
      "family :f: web: fallback: must be a CSS family name",
      3
    )
  end

  test "a family names every platform" do
    compile(family())

    for platform <- [:web, :ios, :android] do
      assert_compile_error(
        family([{platform, nil}]),
        "family :f: missing #{platform}: (every family names web, ios, android)",
        3
      )
    end

    assert_compile_error(family(windows: "{:system, scale: []}"), "unknown option :windows", 3)
  end

  test "a platform binds the system font or a named font with its faces, each with a scale" do
    compile(
      family(
        ios: ~s([name: "Brand", faces: #{@faces}, scale: #{@scale}]),
        android: ~s([name: "Brand", faces: #{@faces}, scale: #{@scale}])
      )
    )

    assert_compile_error(
      family(ios: ~s("SF Pro")),
      "family :f: ios: is {:system, scale: [...]} or [name:, faces: [...], scale: [...]]",
      3
    )

    # Without a scale, a binding gives no emphasis a weight.
    for binding <- [":system", "{:system, []}", ~s([name: "Brand", faces: #{@faces}])] do
      assert_compile_error(family(ios: binding), "family :f: ios: is {:system, scale:", 3)
    end

    assert_compile_error(
      family(android: ~s([name: "Brand"])),
      "family :f: android: is {:system, scale:",
      3
    )

    assert_compile_error(
      family(ios: ~s([name: "Brand", fallback: "serif", faces: #{@faces}, scale: #{@scale}])),
      "family :f: ios: is {:system, scale:",
      3
    )

    assert_compile_error(
      family(ios: ~s([name: "Brand", faces: [], scale: #{@scale}])),
      "family :f: ios: a face is",
      3
    )
  end

  test "design text can't break out of a JS or CSS string or comment" do
    assert_compile_error(
      family(web: ~s([name: "F\\"oo", fallback: "serif", faces: #{@faces}, scale: #{@scale}])),
      "web: name: must be a CSS family name",
      3
    )

    assert_compile_error(family(doc: ~s("F */ x")), "doc: must be a one-line string", 3)

    assert_compile_error(
      family(
        web:
          ~s|[name: "F", fallback: "serif", faces: [[file: "F\\")", weights: {200, 900}, style: :normal]], scale: #{@scale}]|
      ),
      "file in A-Z a-z 0-9 . _ -",
      3
    )

    assert_compile_error(
      ~s|  group "Brand colors\\n  pwn: require(\\"child_process\\")," do\n    color :a, "#111111"\n  end|,
      "must be a one-line string",
      3
    )
  end

  test "groups don't nest" do
    assert_compile_error(
      ~s(  group "Outer" do\n    group "Inner" do\n      color :a, "#111111"\n    end\n  end),
      ~s(group "Inner" inside group "Outer": groups don't nest),
      4
    )
  end

  test "deprecated is a boolean" do
    assert_compile_error(
      ~s(  shadow :card, [y: 5, color: {:black, 0.1}], deprecated: "yes"),
      "deprecated is a boolean",
      3
    )
  end

  test "an option can't replace an argument or be given twice" do
    assert_compile_error(
      ~s(  shadow :card, [y: 5, color: {:black, 0.1}], value: [y: 9, color: {:black, 0.1}]),
      ":value is an argument, not an option",
      3
    )

    assert_compile_error(
      ~s(  shadow :card, [y: 5, color: {:black, 0.1}], deprecated: true, deprecated: false),
      "option :deprecated is given twice",
      3
    )

    assert_compile_error(
      family() <> ~s(\n  font :b, :f, :strong, emphasis: :reading),
      ":emphasis is an argument, not an option",
      4
    )
  end

  # The keys every token has besides its kind's own; options must not set them.
  @reserved [:name, :group, :kind, :line]

  # `declaration` ends in a token that takes options, on line 3 + `offset`.
  defp assert_reserved_refused(declaration, offset) do
    for key <- @reserved do
      assert_compile_error(
        "#{declaration}, #{key}: :x",
        "unknown option #{inspect(key)}",
        3 + offset
      )
    end
  end

  test "a shadow's options can't set its name, group, kind or line" do
    assert_reserved_refused(
      ~s(  color :ink, "#101010"\n  shadow :card, [y: 6, color: {:ink, 0.08}]),
      1
    )
  end

  test "a family's options can't set its name, group, kind or line" do
    assert_reserved_refused(family(), 0)
  end

  test "a font's options can't set its name, group, kind or line" do
    assert_reserved_refused(family() <> "\n  font :hint, :f, :reading, italic: true", 1)
  end

  test "a typography's options can't set its name, group, kind or line" do
    # `name: :x` used to compile into a second typography :x.
    assert_reserved_refused(
      typography("font: :b, text: :t") <> "\n  typography :y, font: :b, text: :t",
      4
    )
  end

  test "lengths that can't be negative" do
    assert_compile_error("  text :t, -16, 20", "greater than 0", 3)
    assert_compile_error("  radius :r, -4", "is not a length", 3)

    assert_compile_error(
      "  shadow :s, y: 5, blur: -20, color: {:black, 0.1}",
      "blur is not negative",
      3
    )
  end

  test "offsets and spread may be negative" do
    compile(
      ~s(  color :black, "#000000"\n  shadow :s, x: -2, y: -5, spread: -3, color: {:black, 0.1})
    )
  end

  test "font names and fallbacks are plain CSS family names" do
    assert_compile_error(
      family(
        web:
          ~s([name: "F", fallback: "sans-serif; color: red } body { display: none", faces: #{@faces}, scale: #{@scale}])
      ),
      "web: fallback: must be a CSS family name",
      3
    )

    assert_compile_error(
      family(web: ~s([name: "F", fallback: "", faces: #{@faces}, scale: #{@scale}])),
      "web: fallback: must be a CSS family name",
      3
    )

    assert_compile_error(
      family(ios: ~s([name: "Brand;", faces: #{@faces}, scale: #{@scale}])),
      "ios: name: must be a CSS family name",
      3
    )
  end

  test "a trailing newline doesn't pass a name, color or file check" do
    assert_compile_error(~s(  color :primary, "#1A73E8\\n"), "write colors as #RRGGBB", 3)

    assert_compile_error(
      ~s(  color :"primary\\n", "#1A73E8"),
      "name must be a snake_case atom",
      3
    )

    assert_compile_error(
      family(
        web:
          ~s([name: "F", fallback: "serif", faces: [[file: "F\\n", weights: {200, 900}, style: :normal]], scale: #{@scale}])
      ),
      "file in A-Z a-z 0-9 . _ -",
      3
    )
  end

  test "face weights are 1..1000, lowest first" do
    for weights <- ["{0, 900}", "{200, 5000}", "{900, 200}"] do
      assert_compile_error(
        family(
          web:
            ~s([name: "F", fallback: "serif", faces: [[file: "F", weights: #{weights}, style: :normal]], scale: #{@scale}])
        ),
        "web: weights: {from, to} with 1 <= from <= to <= 1000",
        3
      )
    end
  end

  test "the web declaration is checked" do
    compile(~s(  web prefix: "acme", fonts_url: "../fonts"))

    assert_compile_error(
      ~s(  web prefix: "acme", fonts_url: "../fonts"\n  web prefix: "acme", fonts_url: "../fonts"),
      "web is declared more than once",
      3
    )

    assert_compile_error(
      ~s(  web prefix: "acme", fonts_url: "f", colour: 1),
      "unknown option :colour",
      3
    )

    assert_compile_error(
      ~s(  web fonts_url: "../fonts"),
      "prefix must be a lower-case CSS class prefix",
      3
    )

    assert_compile_error(~s(  web prefix: "Acme {", fonts_url: "f"), "prefix must be", 3)

    assert_compile_error(
      ~s|  web prefix: "acme", fonts_url: "f\\"), x"|,
      "fonts_url must be a relative path",
      3
    )

    for url <- ["/fonts", "//fonts.example/x"] do
      assert_compile_error(
        ~s(  web prefix: "acme", fonts_url: "#{url}"),
        "fonts_url must be a relative path (no leading /)",
        3
      )
    end

    assert_compile_error(
      ~s(  web prefix: "acme", fonts_url: "f", base_doc: "a */ b"),
      "base_doc must be text without */",
      3
    )

    assert_compile_error(
      ~s(  web prefix: "acme", fonts_url: "f", font_classes_doc: "a\\nb"),
      "font_classes_doc must be one line",
      3
    )

    assert_compile_error(
      ~s(  web prefix: "acme", fonts_url: "f", line_clamps: -1),
      "line_clamps must be a number >= 0",
      3
    )
  end

  test "the swift declaration is checked" do
    [{module, _}] =
      compile(~s(  swift module: "Acme", fonts: "../fonts", font_files: ["OFL.txt"]))

    assert module.__schema__().swift == %{
             module: "Acme",
             fonts: "../fonts",
             font_files: ["OFL.txt"]
           }

    assert_compile_error(
      ~s(  swift module: "Acme"\n  swift module: "Acme"),
      "swift is declared more than once",
      3
    )

    assert_compile_error(~s(  swift module: "Acme", name: "A"), "unknown option :name", 3)

    for name <- ["acme", "Acme Kit", "1Acme", nil] do
      assert_compile_error(
        "  swift module: #{inspect(name)}",
        "module must be an upper camel case Swift name",
        3
      )
    end

    assert_compile_error(
      ~s(  swift module: "Acme", fonts: "/fonts"),
      "fonts must be a relative path (no leading /)",
      3
    )

    assert_compile_error(
      ~s(  swift module: "Acme", fonts: "f", font_files: ["../OFL.txt"]),
      "font_files must be a list of file names",
      3
    )

    assert_compile_error(
      ~s(  swift module: "Acme", font_files: ["OFL.txt"]),
      "font_files: needs fonts:",
      3
    )
  end

  test "the kotlin declaration is checked" do
    [{module, _}] =
      compile(~s(  kotlin package: "com.example.acme", name: "Acme", artifact: "acme-compose"))

    assert module.__schema__().kotlin == %{
             package: "com.example.acme",
             name: "Acme",
             artifact: "acme-compose"
           }

    # The artifact is the name in lower case unless the design gives one.
    [{module, _}] = compile(~s(  kotlin package: "com.example.acme", name: "AcmeKit"))
    assert module.__schema__().kotlin.artifact == "acmekit"

    assert_compile_error(
      ~s(  kotlin package: "com.example.a", name: "A"\n  kotlin package: "com.example.a", name: "A"),
      "kotlin is declared more than once",
      3
    )

    assert_compile_error(
      ~s(  kotlin ["com.example.a"]),
      "kotlin: options must be a keyword list",
      3
    )

    assert_compile_error(
      ~s(  kotlin package: "com.example.a", name: "A", module: "A"),
      "unknown option :module",
      3
    )

    # The package is the library's folder (src/main/kotlin/<package>): at least two lower-case
    # names, so no path of another shape.
    for package <- [
          "acme",
          "Com.Example",
          "com.example.",
          "com..example",
          "com/example",
          "../x.y",
          nil
        ] do
      assert_compile_error(
        "  kotlin package: #{inspect(package)}, name: \"A\"",
        "package must be a Kotlin package of at least two lower case names",
        3
      )
    end

    for name <- ["acme", "Acme Kit", "1Acme", nil] do
      assert_compile_error(
        ~s(  kotlin package: "com.example.a", name: #{inspect(name)}),
        "name must be an upper camel case Kotlin name",
        3
      )
    end

    for artifact <- ["Acme", "acme_compose", "-acme", 1] do
      assert_compile_error(
        ~s(  kotlin package: "com.example.a", name: "A", artifact: #{inspect(artifact)}),
        "artifact must be a Maven artifact id",
        3
      )
    end
  end

  test "a design that takes its tokens from another takes its kotlin declaration" do
    [{tokens, _}] =
      compile(
        ~s(  web prefix: "acme", fonts_url: "f"\n  kotlin package: "com.example.acme", name: "Acme"\n  color :ink, "#101010")
      )

    module = "Design#{System.unique_integer([:positive])}"

    [{components, _}] =
      Code.compile_string(
        "defmodule #{module} do\n  use Prism.Generator.Schema, tokens: #{inspect(tokens)}\nend\n",
        "design.ex"
      )

    assert components.__schema__().kotlin.package == "com.example.acme"

    error =
      assert_raise CompileError, fn ->
        Code.compile_string(
          "defmodule #{module}B do\n  use Prism.Generator.Schema, tokens: #{inspect(tokens)}\n  kotlin package: \"com.example.b\", name: \"B\"\nend\n",
          "design.ex"
        )
      end

    assert Exception.message(error) =~ "kotlin: it comes with the tokens"
  end

  # The design DSL is written without parentheses, as the docs show it, also in a design
  # project that imports the generator's formatter.
  test "mix format keeps the swift and kotlin declarations without parentheses" do
    {formatter, _} = Code.eval_file(".formatter.exs")

    for code <- [
          ~s(swift module: "Acme"\n),
          ~s(kotlin package: "com.example.acme", name: "Acme"\n)
        ] do
      assert IO.iodata_to_binary([Code.format_string!(code, formatter), "\n"]) == code
    end
  end

  test "a design that takes its tokens from another takes its swift declaration" do
    [{tokens, _}] =
      compile(
        ~s(  web prefix: "acme", fonts_url: "f"\n  swift module: "Acme"\n  color :ink, "#101010")
      )

    module = "Design#{System.unique_integer([:positive])}"

    [{components, _}] =
      Code.compile_string(
        "defmodule #{module} do\n  use Prism.Generator.Schema, tokens: #{inspect(tokens)}\nend\n",
        "design.ex"
      )

    assert components.__schema__().swift.module == "Acme"

    error =
      assert_raise CompileError, fn ->
        Code.compile_string(
          "defmodule #{module}B do\n  use Prism.Generator.Schema, tokens: #{inspect(tokens)}\n  swift module: \"Other\"\nend\n",
          "design.ex"
        )
      end

    assert Exception.message(error) =~ "swift: it comes with the tokens"
  end
end
