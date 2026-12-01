defmodule Prism.Generator.Web do
  @moduledoc """
  Generates a web package from a design: a Tailwind preset (`tailwind.preset.js`),
  base CSS (`css/base.css`: font faces and utilities) and, for a design with
  components, component CSS (`css/components.css`; the web mechanics of each
  component are in `Prism.Generator.Web.Components`).

  The templates in `web/` hold the web mechanics (the Tailwind plugin, the
  viewport, safe-area and scrollbar utilities, line clamps); every design value
  comes from the design's tokens, and names and comments from its `web` declaration.
  Fonts come from each family's `web:` binding only; a monospaced family bound
  to the system font is the system's monospaced font (`font_stack/1`).

  The spelling is fixed, so regenerating gives the same bytes:
  upper-case hex and two-decimal alphas in the preset, `0` in box shadows and
  `0px` in text shadows, and `@font-face` sources wrapped at 80 columns.
  """

  require EEx

  alias Prism.Generator.Schema
  alias Prism.Generator.Web.Components

  @dir Path.join(__DIR__, "web")
  @external_resource Path.join(@dir, "tailwind.preset.js.eex")
  @external_resource Path.join(@dir, "base.css.eex")

  EEx.function_from_file(:defp, :preset_js, Path.join(@dir, "tailwind.preset.js.eex"), [
    :design,
    :web
  ])

  EEx.function_from_file(:defp, :base_css, Path.join(@dir, "base.css.eex"), [:design, :web])

  @doc """
  The files of the web target for a design's `__schema__/0`, as
  `[{path, body, design_file}]`: paths relative to the target's folder, and the
  design file each body is made from (the tokens' file for the preset and base
  CSS, the design's own file for the component CSS).
  `mix prism.gen` puts a `Prism.Generator.Header` line naming that file above
  each body.
  """
  def files(%{tokens: tokens, web: web} = design) do
    unless web, do: raise(ArgumentError, "the design has no `web` declaration")

    components =
      case design.components do
        [] -> []
        _ -> [{"css/components.css", Components.css(design), design.file}]
      end

    [
      {"tailwind.preset.js", preset_js(tokens, web), design.tokens_file},
      {"css/base.css", base_css(tokens, web), design.tokens_file}
    ] ++ components
  end

  # ------------------------------------------------------------- tokens

  defp tokens(design, kind), do: for(%{kind: ^kind} = t <- design, do: t)

  # The system's monospaced font in CSS: `ui-monospace` (SF Mono in Safari), SF Mono where
  # it is installed, Menlo on macOS, Consolas on Windows, then CSS's generic family.
  @monospace ~w(ui-monospace SFMono-Regular Menlo Consolas monospace)

  @doc """
  A family's web font as CSS names it, most wanted first: its name and its
  fallback, or for a family the web binds to the system font (only a monospaced
  one), the system's monospaced font.
  """
  def font_stack(%{web: {:system, _}}), do: @monospace
  def font_stack(%{web: web}), do: [web[:name], web[:fallback]]

  @doc "A family's `font-family` value, its font's name quoted."
  def css_family(%{web: {:system, _}} = family), do: Enum.join(font_stack(family), ", ")
  def css_family(%{web: web}), do: "#{css_str(web[:name])}, #{web[:fallback]}"

  defp token(design, kind, name),
    do: Enum.find(tokens(design, kind), &(&1.name == name)) || raise("no #{kind} #{name}")

  # Follows aliases to the value.
  defp resolve(design, kind, name) do
    case token(design, kind, name).value do
      ref when is_atom(ref) -> resolve(design, kind, ref)
      value -> value
    end
  end

  # ------------------------------------------------------------- modes

  # A color with a dark value is a role: a custom property holds its RGB channels in the
  # page's mode, and the web reads the role through it. The mode is the system's or the
  # browser's, unless the page's root sets `data-theme` to "light" or "dark".
  @system_dark "@media (prefers-color-scheme: dark)"
  @not_light ~s(:root:not([data-theme="light"]\))
  @dark ~s(:root[data-theme="dark"])

  @doc """
  The role a color is read through: the color's name when it has a dark value, the role
  it aliases, or `nil` for a color that is the same in both modes.
  """
  def role(design, name) when is_atom(name) do
    case token(design, :color, name) do
      %{dark: _} -> name
      %{value: ref} when is_atom(ref) -> role(design, ref)
      _ -> nil
    end
  end

  def role(_design, _hex), do: nil

  @doc "A role's custom property, `--prism-primary`: its color's RGB channels."
  def property(prefix, role), do: "--#{prefix}-#{key_name(role)}"

  @doc "A role in CSS, `rgb(var(--prism-primary))`; with an alpha, `rgb(var(…) / 0.2)`."
  def role_css(prefix, role, alpha \\ nil)
  def role_css(prefix, role, nil), do: "rgb(var(#{property(prefix, role)}))"
  def role_css(prefix, role, alpha), do: "rgb(var(#{property(prefix, role)}) / #{alpha})"

  @doc "A role's color in dark mode, as `#RRGGBB`."
  def dark(design, name), do: dark_value(design, token(design, :color, name).dark)

  defp dark_value(_design, "#" <> _ = hex), do: hex

  defp dark_value(design, ref) do
    case token(design, :color, ref) do
      %{dark: dark} -> dark_value(design, dark)
      %{value: value} -> dark_value(design, value)
    end
  end

  @doc """
  CSS that holds `rules` in dark mode: under the system's or browser's dark mode unless
  the root is `data-theme="light"`, and wherever it is `data-theme="dark"`. `rules` is a
  function of the root's selector that returns the rules' text.
  """
  def in_dark(rules) do
    inner = @not_light |> rules.() |> String.trim_trailing("\n") |> indent()
    "#{@system_dark} {\n#{inner}\n}\n\n#{rules.(@dark)}"
  end

  defp indent(text) do
    text
    |> String.split("\n")
    |> Enum.map_join("\n", &if(&1 == "", do: "", else: "  " <> &1))
  end

  # The roles' custom properties in base.css: light on the root, dark in dark mode.
  defp color_properties(design, web) do
    case for(%{kind: :color, dark: _} = t <- design, do: t) do
      [] ->
        ""

      roles ->
        lines = fn hex_of ->
          Enum.map_join(roles, "", fn t ->
            {r, g, b} = rgb(hex_of.(t))
            "  #{property(web.prefix, t.name)}: #{r} #{g} #{b};\n"
          end)
        end

        light = lines.(&resolve(design, :color, &1.name))
        dark = lines.(&dark(design, &1.name))
        example = property(web.prefix, hd(roles).name)

        """
        /* ==========================================================================
           Colors
           ========================================================================== */

        /* The roles, as RGB channels: rgb(var(#{example})). Light by default; dark under
           the system's or browser's dark mode, unless <html data-theme="light">, and
           always under <html data-theme="dark">. */
        :root {
          color-scheme: light;
        #{light}}

        #{in_dark(&"#{&1} {\n  color-scheme: dark;\n#{dark}}\n")}
        """
    end
  end

  # The preset's dark mode: an app's own `dark:` utilities follow the roles' switch.
  defp preset_dark_mode(design) do
    if Enum.any?(design, &(&1.kind == :color and Map.has_key?(&1, :dark))) do
      light = ~s([data-theme="light"])
      dark = ~s([data-theme="dark"])
      system = js_str("#{@system_dark} { &:not(:where(#{light}, #{light} *)) }")
      forced = js_str("&:where(#{dark}, #{dark} *)")

      """
        // `dark:` utilities follow Prism's roles: the system's or browser's dark mode,
        // unless <html data-theme="light">, and always under <html data-theme="dark">.
        darkMode: [
          "variant",
          [
            #{system},
            #{forced},
          ],
        ],
      """
    else
      ""
    end
  end

  # JS object keys: bare when they're identifiers, quoted otherwise.
  defp key(name) when is_integer(name), do: Integer.to_string(name)

  defp key(name) do
    key = name |> to_string() |> String.replace("_", "-")
    if key =~ ~r/\A[A-Za-z_$][A-Za-z0-9_$]*\z/, do: key, else: js_str(key)
  end

  # Groups as `// comment` blocks; `blank` puts an empty line between groups.
  defp js_groups(design, kind, indent, blank, line_fun) do
    pad = String.duplicate(" ", indent)

    tokens(design, kind)
    |> Enum.chunk_by(& &1.group)
    |> Enum.map(fn [first | _] = group ->
      comment = if first.group, do: ["#{pad}// #{comment!(first.group)}\n"], else: []
      [comment | Enum.map(group, &"#{pad}#{line_fun.(&1)}\n")]
    end)
    |> Enum.intersperse(if(blank, do: "\n", else: []))
    |> IO.iodata_to_binary()
    |> String.trim_trailing("\n")
  end

  # A role through its custom property, with Tailwind's opacity modifier (`bg-primary/20`).
  defp preset_colors(design, web),
    do:
      js_groups(design, :color, 6, true, fn t ->
        value =
          case role(design, t.name) do
            nil -> resolve(design, :color, t.name)
            role -> "rgb(var(#{property(web.prefix, role)}) / <alpha-value>)"
          end

        "#{key(t.name)}: #{js_str(value)},"
      end)

  defp preset_shadows(design, web) do
    js_groups(design, :shadow, 8, false, fn t ->
      css =
        shadow_css(design, resolve(design, :shadow, t.name),
          zero: "0",
          alpha: 2,
          prefix: web.prefix
        )

      "#{key(t.name)}: #{js_str(css)},"
    end)
  end

  defp px_lines(design, kind, key_fun),
    do:
      Enum.map_join(
        tokens(design, kind),
        "\n",
        &"        #{key(key_fun.(&1))}: #{js_str("#{&1.value}px")},"
      )

  defp preset_spacing(design), do: px_lines(design, :space, & &1.key)
  defp preset_heights(design), do: px_lines(design, :height, & &1.key)
  defp preset_max_heights(design), do: px_lines(design, :max_height, & &1.name)

  defp preset_text_sizes(design) do
    Enum.map_join(
      tokens(design, :text),
      "\n",
      &"        #{key(&1.name)}: [#{js_str("#{&1.size}px")}, #{js_str("#{&1.line_height}px")}],"
    )
  end

  # Fonts in runs of the same family, each run under the family's comment.
  defp by_family(design, fun) do
    tokens(design, :font)
    |> Enum.chunk_by(& &1.family)
    |> Enum.map_join("\n", fn [first | _] = fonts ->
      family = token(design, :family, first.family)

      "        // #{comment!(family_note(family))}\n" <>
        Enum.map_join(fonts, "\n", &fun.(&1, family))
    end)
  end

  defp preset_font_families(design) do
    by_family(design, fn font, family ->
      "        #{key(font.name)}: [#{Enum.map_join(font_stack(family), ", ", &js_str/1)}],"
    end)
  end

  defp preset_font_classes(design) do
    by_family(design, fn font, family ->
      italic = if font[:italic], do: ~s(\n          "font-style": "italic",), else: ""
      weight = Schema.weight(family, :web, font.emphasis)

      """
              #{js_str(".font-#{key_name(font.name)}")}: {
                "font-family": #{js_str(Enum.join(font_stack(family), ", "))},
                "font-weight": #{js_str("#{weight}")},#{italic}
              },\
      """
    end)
  end

  defp key_name(name), do: name |> to_string() |> String.replace("_", "-")

  defp font_faces(design) do
    for %{web: [_ | _] = web} = family <- tokens(design, :family), face <- web[:faces] do
      {from, to} = face[:weights]

      %{
        family: web[:name],
        sizes: sizes(family.doc),
        file: face[:file],
        weights: "#{from} #{to}",
        style: face[:style],
        first: face == hd(web[:faces])
      }
    end
  end

  # A family's size range: "Headings (> 20px)" → "> 20px", or nil.
  defp sizes(doc) do
    case Regex.run(~r/\(([^()]+)\)$/, doc) do
      [_, sizes] -> sizes
      nil -> nil
    end
  end

  # The preset's comment above a family's fonts: "Acme Sans (> 20px sizes)", or "System
  # monospace" for the system's monospaced font.
  defp family_note(%{web: {:system, _}}), do: "System monospace"

  defp family_note(%{web: web, doc: doc}) do
    case sizes(doc) do
      nil -> web[:name]
      sizes -> "#{web[:name]} (#{sizes} sizes)"
    end
  end

  # base.css's comment above a family's faces: "Acme Sans - Variable font for sizes > 20px".
  defp face_note(%{family: family, sizes: nil}), do: "#{family} - Variable font"

  defp face_note(%{family: family, sizes: sizes}),
    do: "#{family} - Variable font for sizes #{sizes}"

  # Wrapped like prettier does at 80 columns.
  defp font_src(face, web) do
    url = "url(#{css_str("#{web.fonts_url}/#{face.file}.woff2")})"
    line = ~s{  src: #{url} format("woff2-variations");}

    if String.length(line) > 81,
      do: ~s{  src: #{url}\n    format("woff2-variations");},
      else: line
  end

  # `.<prefix>-text-shadow` for :default, `.<prefix>-text-shadow-<name>` for the others.
  defp text_shadows(design, web) do
    for t <- tokens(design, :text_shadow) do
      class =
        if t.name == :default,
          do: "#{web.prefix}-text-shadow",
          else: "#{web.prefix}-text-shadow-#{key_name(t.name)}"

      {class, shadow_css(design, t.value, zero: "0px", spread: false, prefix: web.prefix)}
    end
  end

  # ------------------------------------------------------------ values

  # A shadow: [inset:, x:, y:, blur:, spread:, color: {color, alpha}]. `zero` is how 0 is
  # written; `alpha: 2` writes the alpha with two decimals (the preset's style).
  @doc false
  def shadow_css(design, shadow, opts) do
    zero = Keyword.fetch!(opts, :zero)
    length = fn n -> if n == 0, do: zero, else: "#{n}px" end
    {color, alpha} = shadow[:color]

    alpha =
      if opts[:alpha],
        do: :erlang.float_to_binary(alpha / 1, decimals: opts[:alpha]),
        else: number(alpha)

    color =
      case role(design, color) do
        nil ->
          {r, g, b} = rgb(resolve(design, :color, color))
          "rgba(#{r}, #{g}, #{b}, #{alpha})"

        role ->
          role_css(Keyword.fetch!(opts, :prefix), role, alpha)
      end

    lengths =
      [shadow[:x] || 0, shadow[:y] || 0, shadow[:blur] || 0] ++
        if(opts[:spread] == false, do: [], else: [shadow[:spread] || 0])

    inset = if shadow[:inset], do: "inset ", else: ""
    "#{inset}#{Enum.map_join(lengths, " ", length)} #{color}"
  end

  # Design text is checked by the schema; these keep the generated files well-formed for
  # any data a generator is given.
  defp js_str(text) do
    escaped =
      for <<c::utf8 <- text>>, into: "" do
        case c do
          ?" -> ~S(\")
          ?\\ -> ~S(\\)
          c when c < 0x20 or c in [0x7F, 0x2028, 0x2029] -> "\\u" <> hex4(c)
          c -> <<c::utf8>>
        end
      end

    ~s("#{escaped}")
  end

  @doc false
  def css_str(text) do
    escaped =
      for <<c::utf8 <- text>>, into: "" do
        case c do
          ?" -> ~S(\")
          ?\\ -> ~S(\\)
          c when c < 0x20 or c == 0x7F -> "\\" <> Integer.to_string(c, 16) <> " "
          c -> <<c::utf8>>
        end
      end

    ~s("#{escaped}")
  end

  defp hex4(c), do: c |> Integer.to_string(16) |> String.pad_leading(4, "0")

  # A `/** … */` block, then an empty line; nothing without a doc.
  @doc false
  def doc_block(nil), do: ""

  def doc_block(doc) do
    if String.contains?(doc, "*/"), do: raise(ArgumentError, "#{inspect(doc)} contains */")

    lines =
      doc
      |> String.trim_trailing("\n")
      |> String.split("\n")
      |> Enum.map_join(fn
        "" -> " *\n"
        line -> " * #{line}\n"
      end)

    "/**\n#{lines} */\n\n"
  end

  # A `// comment` line in the preset's plugin; nothing without a doc.
  defp line_comment(nil, _indent), do: ""
  defp line_comment(doc, indent), do: "#{String.duplicate(" ", indent)}// #{comment!(doc)}\n"

  # Text in a `//` or `/* */` comment: it can't be escaped, so it must be one line.
  defp comment!(text) do
    if String.contains?(text, "*/") or Regex.match?(~r/[\x{0}-\x{1F}\x{2028}\x{2029}]/u, text),
      do: raise(ArgumentError, "#{inspect(text)} can't be written in a comment")

    text
  end

  @doc false
  def rgb("#" <> hex) do
    <<r::8, g::8, b::8>> = Base.decode16!(hex, case: :mixed)
    {r, g, b}
  end

  @doc false
  def number(n) when is_integer(n), do: Integer.to_string(n)
  def number(n) when n == trunc(n), do: Integer.to_string(trunc(n))
  def number(n), do: Float.to_string(n)
end
