# 0001: Design format: an Elixir DSL for tokens and components, generated per target

Status: proposed, 2026-10-31

## Context

A design system that ships to the web and to native apps needs the same values on every platform. When each platform copies them by hand, they drift, and component code drifts from the system's own tokens.

The fix is one design with a generator per target, and the generated code committed so every change is reviewable. There are three layers:

- **The generator** (`generator/`, a Mix project of its own) is generic: the schema a design is written in, and the generators. It knows nothing about any particular design.
- **The design** (`design/`, a Mix project that depends on the generator) is the input: a module written in the schema's DSL.
- **Targets** (`targets/<target>/`) are what the generators produce, one folder per target, published or imported from there. A target is anything a generator generates for: an app platform (`targets/web/`, `targets/swift/`), or a design tool (a DTCG tokens file, CSS variables and an SVG overview in `targets/design-tools/`, [ADR 0005](0005-design-tools.md)).

The design and the generators meet only at the schema's public data, `__schema__/0`: a contract that either side can rely on.

## Decision

The format has these parts:

| Layer | What | Where |
|---|---|---|
| Schema | The DSL and its rules: what a valid design is | the generator: `Prism.Generator.Schema` |
| Tokens | Colors, shadows, text shadows, spacing, sizes, radii, font families and faces, fonts, text sizes, and typography tokens (`typography`) built from a font and a text size | the design: a module that uses `Prism.Generator.Schema` (`__schema__/0` returns it as data) |
| Components | Components with a base style, parts, variants and states, built from tokens, with per-target bindings | the design: the tokens' module, or a module that takes its tokens from it (`use Prism.Generator.Schema, tokens: Tokens`) |
| Generators | Web (Tailwind preset and CSS), React components ([ADR 0004](0004-react-components.md)), design tools ([ADR 0005](0005-design-tools.md)), Swift ([ADR 0009](0009-swift-target.md)), Kotlin ([ADR 0015](0015-kotlin-target.md)); Phoenix components at compile time, without files ([ADR 0003](0003-phoenix-components.md)) | the generator: `Prism.Generator.*` and `mix prism.gen` |
| Targets | What the generators produce | `targets/<target>/`, where each one is published or imported from |

Today the generator has the schema (tokens, typography and components), the web generator for `tailwind.preset.js`, `css/base.css` and `css/components.css`, the React generator for `src/*.tsx`, the design-tool generator for `tokens.json`, `tokens.css` and `overview.svg`, the Swift generator for a Swift package, and the Kotlin generator for an Android library.

1. **Tokens are declared, not computed.**

   ```elixir
   group "Brand colors" do
     color :accent, "#1A73E8"
   end
   color :link, :accent                       # alias: same value, its own name
   shadow :card, y: 5, blur: 20, color: {:black, 0.1}
   shadow :raised, :card, deprecated: true
   font :button, :text, :strong               # web: font-button
   text :button, 18, 18                       # web: text-button
   radius :default, {0.25, :rem}
   ```

   Fonts (family and emphasis, what the text is for: [ADR 0013](0013-emphasis-per-family.md)) and text sizes (size and line height) are two lists of primitives, because a Tailwind preset has two key sets for `font-…` and `text-…`, and a design system may name them differently.

   Typography is therefore an explicit composite token, `typography`, that references one `font` and one `text` entry:

   ```elixir
   typography :title1, font: :title1, text: :title1
   ```

   Both references are required. The schema checks that each one names an entry of its own list (`font:` a font, `text:` a text size) declared before the typography token. Native generators read only the `typography` tokens for type, never the two lists, so no platform pairs a font with a size on its own. The web target doesn't read them: its `font-…` and `text-…` classes stay as they are, so the web files don't change.

2. **Fonts per platform.** A family is a role that each platform binds to a font. Fonts refer to the role and name an emphasis, so `font :title1, :display, :headline` stays platform-neutral:

   ```elixir
   emphases [:reading, :strong, :headline]
   family :display,
     doc: "Headings (> 20px)",
     web: [name: "Acme Sans", fallback: "sans-serif", faces: [...], scale: [reading: 400, strong: 700, headline: 800]],
     ios: {:system, scale: [reading: 400, strong: 600, headline: 700]},
     android: {:system, scale: [reading: 400, strong: 700, headline: 800]}
   ```

   - Every family must name `web`, `ios` and `android`, so adding a platform forces a choice. A binding is the system font or a named font with its faces, for a brand font, each with its `scale:`, the font's weight of every emphasis ([ADR 0013](0013-emphasis-per-family.md)).
   - The system font is SF Pro on iOS (`Font.system`, which picks the Display or Text optical size itself and supports Dynamic Type) and Roboto on Android (`FontFamily.Default`). The web has a system binding only for a monospaced family.
   - Emphases, italic, sizes and line heights are shared by all platforms; each binding's scale gives an emphasis its weight in that platform's font. Sizes are px on the web, pt on iOS and sp on Android.
   - A family may be `monospaced: true`, for code; its fonts are monospaced. Where a platform binds it to the system font, it is that platform's monospaced system font, which each generator maps to its own face: SF Mono on iOS and macOS (`monospacedSystemFont`), `FontFamily.Monospace` on Android, and on the web the CSS stack `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` (`ui-monospace` is SF Mono in Safari; the others are SF Mono where it is installed, macOS's Menlo, Windows's Consolas and CSS's generic family). A named font is drawn as it is, so a monospaced family that names one names a monospaced font. It is the family, not each font, so every platform draws all of its fonts alike, and the design tools get one monospaced family (ADR 0005).
   - Each generator reads only its own platform's binding. The web target reads `web:`; the family names don't appear in it.

3. **Components: a shared look, mechanics per target, and bindings only where a value really differs** (`Prism.Generator.Schema.Components`).

   ```elixir
   component :button, web: [section: "Buttons"] do
     style typography: :button, radius: :default, transition: {150, :ease_in_out}
     part :label
     part :icon
     part :spinner, component: :spinner

     variant :primary, background: :accent, foreground: :white, padding: [y: 15, x: 16] do
       state :pressed, padding: [top: 16, bottom: 14], shadow: :pressed
       state :disabled, opacity: 0.5

       with_part :icon, padding: [y: 4, x: 16], gap: 12 do
         state :pressed, padding: [top: 5, bottom: 3]
       end
     end

     state :loading do
       part :label, opacity: 0
     end

     variants :tone, default: :accent do
       variant :danger, background: :error, foreground: :white
     end
   end
   ```

   A component is one concept (a button, an input, a checkbox): its look, and how a state changes it. What it does is never part of a design. [ADR 0012](0012-semantic-input-metadata.md) adds typed semantic input metadata; the form consumer owns its behavior. A component has four layers:

   1. **The shared look**, which every target reads. `style` is the component's own look. A `variant` is a look to choose: variants outside a `variants` block are the `:variant` axis, a `variants :tone` block is a second axis that combines with the first, and `aliases:` gives a variant more names. `default:` (on the component for the `:variant` axis, on a `variants` block for its axis) is the axis's variant when the app picks none: one of its variants, or a name without a look of its own, which has no class. A `part` is a named piece, in the design's order; `component:` makes it another component, which a target draws itself (a button's spinner) or leaves to the app, in the part's place, where the app renders that component with its own choices (an image picker's button, [ADR 0011](0011-image-picker.md)). A `state` changes the look while it holds; where a state the app sets and the pointer or the focus (`pressed`, `hovered`, `focused`) change one property of one element, the app's state wins ([ADR 0008](0008-app-state-over-interaction.md)). A variant or a state changes a part by naming it again; a part's own state changes only that part. A `with_part` is the look while the component has one of its parts, in the component or in a variant: a button with an icon is spaced differently. It is not a variant, because whether the part is there decides it, not a choice of the app's. A `with_variant` is the look while the component has a variant of another axis too, in a variant (a tone's look on a secondary button: `with_variant :secondary, foreground: :error`) or in a flag; a list of variants gives each the same look. A `flag` is a look the app turns on or off, `default: false` unless the design says `true`: its own properties are its look on any variant, its `with_variant`s its look with one, and a `with_variant` in one of those its look with a variant of a third axis too (a padded plain button's small look: `with_variant :small` in the `padded` flag's `with_variant :plain`). A part's `position:` (`:start` or `:end`) lets the app put the part at either side of the content, the value being the side without a choice; the side follows the text's direction. A part that is another component may pick that component's variants with `variants:`, one per axis (`part :spinner, component: :spinner, variants: [size: 20]`). A variant may be named by a whole number above 0 instead of a name, such as a size in px (`variant 16, size: 16`); an axis's variants, aliases and default are then all numbers ([ADR 0007](0007-spinner-sizes-progress.md)). A `value` is a number from 0 to 100 the app gives or leaves out, such as a spinner's progress, and its properties are the look while the app gives it; a variant changes it by naming it again, as a part; each target knows the values of its components by name and draws what follows the number (`value :progress, stroke: {16, :percent}, track: :grey4`, ADR 0007).
      - States have a fixed meaning that every target knows, and are participles, as in Compose, SwiftUI and Material 3's tokens: `:pressed`, `:hovered`, `:focused`, `:disabled`, `:checked`, `:selected`, `:loading`, `:invalid`. Each target maps them (on the web `:pressed` is `:active`).
      - Properties are a fixed, typed list: `background`, `foreground` and `placeholder` (colors); `border` and `outline` (`[width:, color:]`, plus `offset:` for the outline and `sides:` for a border on some sides only, the sides of padding, [ADR 0010](0010-text-field-prefix.md); a state may give only some); `radius`; `padding`, `margin` and `inset` (sides: `top`, `right`, `bottom`, `left`, `x` for left and right, `y` for top and bottom); `gap`, `size`, `width` ([ADR 0011](0011-image-picker.md)), `height`, `min_height` and `max_height`; `typography`; `emphasis` (an emphasis's name); `decoration`; `shadow`; `opacity`; `transition` and `rotation` (`{milliseconds, easing}`); `stroke`, the width of a line the component draws (a ring's), and `track`, the color of the line beyond a value's length.
      - A value is a token reference or a literal of the property's type. Colors are a color's name, `{color, alpha}`, `"#RRGGBB"` or `:transparent` (so no color token may be named `:transparent`). Lengths are px (points on iOS, dp on Android), `{n, :rem}` or `{n, :percent}`; a radius or a maximum height may also name its token. A `typography` is a typography token, or `[font: font, text: text | {size, line_height}]` for a pairing no typography token has. A shadow is always a token. An emphasis is an emphasis's name. Durations, opacities and the other lengths are literals, because the format has no tokens for them.
   2. **Platform mechanics are not design.** Display and layout, cursors, focus rings, appearance resets, keyframes, the spinner's image and the checkbox's check mark image on the web (later ripple on Android, haptics on iOS) live in the target's module in `generator/`. For the web that is `Prism.Generator.Web.Components`. Its mechanics are keyed on component and part names, as a platform library's are: it knows the components by name (`:button`, `:radio`, …) and their parts by name (the radio's `:control` and `:label`, the tag's `:label`, …), and writes every variant and state the design gives them. A design component or part that a target doesn't know fails that target's generation, also a part without a look of its own that only a variant changes. So for components and parts the names are the generator's vocabulary as well as the design's. A component with a native design only is `native: true` ([ADR 0017](0017-native-only-components.md)): the Swift and Kotlin targets write it, and the web, React, Phoenix and design-tool targets leave it out, so none of them needs mechanics for it until a web design exists. It has no `web:` binding anywhere, and only another native-only component may have it as a part.
   3. **A value that really differs per platform** gets a namespaced binding in the design, `web:`, `ios:` or `android:`, the way `family` binds a font per platform. A binding holds properties, whose values replace the shared ones on that target only, and keys of the target's own: the web's are `section:` and `doc:` (the comments of its file). A target reads only its own binding and falls back to the shared value. The schema refuses a key a target doesn't know, at compile time on the line, and a value a target can't write (on the web: a color with alpha for the checkbox's check mark, which is drawn into an image; a spinner's background, because a spinner is drawn in its foreground color; a spinner size in percent, which a loading button can't halve; and a spinner's progress stroke other than a percentage, since its ring is drawn in a box of 100). A target fails when a value or key of the design is written nowhere, so nothing is silently ignored. `ios:` and `android:` take only properties for now: the Swift target ([ADR 0009](0009-swift-target.md)) reads `ios:` in place of the shared values, the Kotlin target ([ADR 0015](0015-kotlin-target.md)) `android:`.
   4. **Apps adjust a component through its own API**: an extra class or attributes in Elixir (`Prism.Generator.Phoenix`, [ADR 0003](0003-phoenix-components.md)), modifiers and the component's looks in Swift ([ADR 0009](0009-swift-target.md)), a `Modifier` and the component's looks in Kotlin ([ADR 0015](0015-kotlin-target.md)). Never by editing generated files.

   This is the split of Material 3's component tokens (one set of values for every platform, the mechanics in each platform's library), of Style Dictionary (a platform-neutral source, with a transform and a format per platform) and of the Design Tokens Community Group format's `$extensions` (tool-specific data under its own namespace).

   On the web a class is made of the design's names, with `-` for `_`, and says what kind of name it is, as BEM does (and Carbon's and Material's own CSS). `Prism.Generator.Web.Classes` derives them, for the CSS and for the Phoenix components alike:

   | Name | Class | Example |
   |---|---|---|
   | component | `.<prefix>-<component>` | `.prism-button` |
   | part | `__<part>` after its component | `.prism-button__label` |
   | variant, of any axis | `--<variant>` | `.prism-button--primary`, `.prism-button--danger` |
   | state the app sets | `--<state>` after the component, or after the part it belongs to | `.prism-button--loading`, `.prism-select__option--selected` |
   | look with a part | `--with-<part>` | `.prism-button--primary.prism-button--with-icon` |
   | look with a variant | the other variant's class, then its own | `.prism-button--secondary.prism-button--danger` |
   | flag | `--<flag>`, after a variant's class for its look with one, and before a third axis's variant's class for its look with two | `.prism-button--text.prism-button--padded`, `.prism-button--text.prism-button--padded.prism-button--small` |
   | value, while the app gives one | `--<value>` | `.prism-spinner--progress` |
   | variant named by a number | `--<number>` | `.prism-spinner--16` |

   - A part never reads as a variant: a flat class such as `prism-button-label` could be either, `prism-button__label` can't. So a variant may have a part's name (`--icon` and `__icon`); the schema keeps every other pair of a component's names apart (variants, parts, states, flags, looks with a part), as their modifier classes or the native targets' names would clash.
   - The axis is not in the class: a component's variant names are unique across its axes (the schema checks it), so `--danger` is enough.
   - A state that is the browser's is its pseudo-class instead (`:active`, `:hover`, `:focus`, `:disabled`, `:checked`) on a form control, and a field's `focused` is `:focus-within`, the focus of the control it holds; see `Prism.Generator.Web.Components`.
   - A part that is another component has that component's class (`.prism-spinner` in a button), and the classes of the variants it picks (`.prism-spinner--20`).

   Renaming a design name renames its class; there is no binding for class names.

4. **The design names its web files, its Swift package and its Kotlin library.** A `web` declaration gives the class prefix (`prefix: "acme"` gives `.acme-text-shadow`), where the CSS finds the font files, how many line-clamp classes to write, and the comments at the top of each file (`components_doc:` for `css/components.css`). A `swift` declaration gives the Swift package's module, which prefixes its types (`module: "Acme"` gives `AcmeButtonStyle`), and, for fonts the package bundles, the folder their files are in (`fonts:`) and the files that go with them (`font_files:`, such as the licence). A `kotlin` declaration gives the Kotlin package, the prefix of its types and the object of its tokens (`package: "com.example.acme", name: "Acme"` gives `AcmeButton` and `Acme.Colors`), and its Maven artifact (`artifact:`). A design that takes its tokens from another takes that design's `swift` and `kotlin` declarations. The templates hold no names of their own, so the same generator serves any design.

5. **Mistakes fail at compile time and point at their line:**
   - an unknown option, property or token kind;
   - a name that isn't a snake_case atom;
   - a duplicate, or a `web` declaration given twice;
   - a value of the wrong type (a lower-case hex color, an emphasis that isn't one of the design's emphases, a scale weight that isn't one of 100, 200, …, 1000, face weights outside 1..1000, a negative size or blur);
   - emphases declared after a family, or a scale that doesn't give every emphasis in order, or gives one a lighter weight than the one before;
   - text that can't be written safely into the generated JavaScript and CSS: a quote, a backslash, a line break or `*/` in a group or doc, and anything but letters, digits, spaces, `_` and `-` in a font name or fallback;
   - a nested `group`;
   - a family that doesn't bind `web`, `ios` and `android`, or binds one to something other than the system font or a named font with faces, each with a scale;
   - a reference to a missing token, or one of the wrong kind;
   - a node in the wrong place: a `state` outside a component, a part inside a part, a token or a `group` inside a component, a component inside a `group`;
   - an unknown property, state or binding key; an option named like a node's own fields (`name:`, `kind:`, `group:`, `line:`) is refused as an unknown option;
   - a variant named by neither a snake_case atom nor a whole number above 0, an axis with both, or a default or alias of the other kind; a part's `variants:` on a part that isn't another component, or naming an axis or a variant that component doesn't have, or an alias;
   - two variants, aliases, states, flags or looks with a part of a component with one name, or a part with the name of one of them but a variant; a change to a part the component doesn't declare or a look with one; a `component:` that isn't another component;
   - a `with_variant` that names no variant, an alias, or a variant of its own variant's axis; a flag's `default:` that isn't `true` or `false`; a `position:` other than `:start` or `:end`, or on a part that is another component;
   - on the web, a look, a web key or a state of a part that is another component, outside a variant: the web writes that part only by its own component's rules, so a variant or a state of the component changes it instead;
   - a `native:` other than `true` or `false`; a `web:` binding on a native-only component or any of its nodes; a native-only component as a part of a component the web writes.

6. **Naming:**
   - Design names are snake_case atoms.
   - Web keys replace `_` with `-` (`btn_pressed` → `btn-pressed`).
   - Swift uses camelCase (`Shadows.prismBtnPressed`) and escapes keywords; a variant named by a number has its axis's name in front (`size16`).
   - Kotlin uses camelCase for tokens (`Shadows.prismBtnPressed`) and UpperCamelCase for an enum's cases (`PrismButtonVariant.Primary`), and escapes keywords; a variant named by a number has its axis's name in front (`Size16`).

7. **Targets read `__schema__/0`, never the source or the schema's internals.** The data it returns is documented in `Prism.Generator.Schema`. Each target is a module with `files/1`, from that data to `[{path, body, design_file}]`, plus its templates; `design_file` is the design file the body is made from. One task, `mix prism.gen [--check]`, generates every target named in the design project's config (`config :prism_generator, design: MyApp.Design, targets: [web: "../targets/web"]`); it never names a design itself. It writes each file with `Mix.Generator.create_file/3`, starting with a `Prism.Generator.Header` line: `Generated by prism (mix prism.gen). Do not edit: change <design file> and regenerate.`, where the design file is the one the file is made from (the tokens' file for the preset and the base CSS, the components' file for the component CSS), named from the folder that holds both it and the target. It never overwrites a file that doesn't start with exactly that line, naming any design file. A file that no target generates now (a renamed or removed component's) is left over, and the task removes it: a regular file, not a link, of a type the targets write, in a folder a target writes into (not the folders below it), that starts with exactly that line. Everything else there stays: hand-written files (a `package.json`, a note that mentions the line), links, and the folders below. A target may name the folders its build compiles every source below (`source_folders/1`, the Kotlin library's `src/main/kotlin`): a left-over file there is found at any depth, and the folders it leaves empty go too. A target may also copy a file the design names, such as a font (`{:copy, source}`): a copy has no header, is written byte for byte, and `--check` compares its bytes. A target names the folders it copies into, and they are the generator's: a copy replaces the file at its path (never a link or a folder), any file there that no target copies now is left over too, and a linked copy folder fails the task. `--check` writes nothing and fails when any file would change or is left over. A new target adds a module and templates, not a task.
   - Web (`Prism.Generator.Web`): EEx templates named after the files they produce (`generator/lib/web/tailwind.preset.js.eex`, `base.css.eex`) that splice in the design's values, and `Prism.Generator.Web.Components` for `css/components.css`, with each component's mechanics. Its spelling is fixed, so regenerating gives the same bytes: upper-case hex and two-decimal alphas in the preset, lower-case hex and `rgba()` in the component CSS, `0` in box shadows (`0px` in the select's list), `0px` in text shadows, and `@font-face` sources wrapped at 80 columns. The component CSS's images (the check mark, the spinner's mask) are inline `data:` URIs: an app imports the CSS into its own stylesheet, where a relative URL would resolve against the app.
   - React (`Prism.Generator.React`): a TSX file per component, from the same markup data as the Phoenix components; see [ADR 0004](0004-react-components.md).
   - Design tools (`Prism.Generator.DesignTools`): the tokens as DTCG 2025.10 JSON and as CSS custom properties, and an SVG overview of the tokens and the components; see [ADR 0005](0005-design-tools.md).
   - Swift (`Prism.Generator.Swift`): a Swift package with the tokens and every component in SwiftUI's own form for its kind: a `ButtonStyle` for the button, a `ProgressViewStyle` for the spinner, a `ToggleStyle` for the checkbox, a `ViewModifier` for the text field and the text area, and a view for the others (the select on `Menu`). Each axis is an enum of the design's values; flags and the states the app sets are parameters; pressed, disabled and checked come from SwiftUI. Each component's looks, with the `ios:` bindings applied, are laid over each other in the order the web's CSS makes them win. Type comes from the `typography` tokens and the components' typography pairs, never from the font and text lists alone. See [ADR 0009](0009-swift-target.md).
   - Kotlin (`Prism.Generator.Kotlin`): an Android library with the tokens and every component as a composable in Compose's own form for its kind: on Compose's `clickable`, `toggleable` and `selectable` for the button, the checkbox and the radio, a `BasicTextField` with a decorator for the text field and the text area, Material's `ExposedDropdownMenuBox` for the select, and a box for the others. The looks are laid over each other by the Swift target's rule (`Prism.Generator.Looks`), with the `android:` bindings. See [ADR 0015](0015-kotlin-target.md).

8. **The generated files are committed** in `targets/<target>/`. CI regenerates them and fails when they differ from what is committed, so reviewers see every change to them. The generator compiles and tests on its own, without the design, so the compiler refuses any reference from the generator to a design; CI also checks that it mentions none of the design's values.

## Alternatives

| Option | Why not |
|---|---|
| Style Dictionary / W3C design-token JSON | The standard for tokens, but it has no components with variants and states, needs a Node toolchain next to Elixir, and generators would fight its transforms to reproduce an existing package byte for byte. A later generator can export design-token JSON from `__schema__/0` for tools that need it. |
| Keep the CSS as the source and parse it for native platforms | It makes the CSS mechanics the contract, and there is still no place for the values the CSS hard-codes. |
| Tokens only, components hand-written per platform | That is the drift this format removes. Components are where platforms most need the same numbers. |
| A data file (`.exs` maps) instead of macros | Simpler, but no compile-time errors with line numbers. |
| Schema, generators and the design in one Mix project | Simpler at first, but the split is then only a convention plus a CI script, the generic part grows assumptions about the design, and it can't be built on its own. Two sibling Mix projects, with the design depending on the generator by path, let the compiler enforce the split. |
| An umbrella project | More structure than two projects need, and not the usual way to keep a framework and one of its users in one repository; sibling projects with a path dependency are. |

## Consequences

- One language and one review for every platform's styling. Native apps get the same numbers as the web by construction.
- Editing the look means editing Elixir and running the generators. A docs generator can later turn a design into token tables.
- The web templates still look like CSS and JavaScript, and the component mechanics read as CSS declarations in `Prism.Generator.Web.Components`. Reviewers see web mechanics there and design values in the design.
- A target knows its components by name, as a platform library does. A new kind of component needs its mechanics in each target; a new variant, part or state of a known component needs only the design.
- The generator can move to its own repository without changes to its code: move `generator/` and change the design's one dependency line from `path:` to git or Hex.
