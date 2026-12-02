# Prism

A Tailwind-based UI framework for scientific software, published on npm as `@novasoftwarefoundation/prism`.

Part of the [Nova Software Foundation](https://novasf.org) - open source software for science.

To use Prism in an app, see the package's README: [targets/web/README.md](targets/web/README.md) (install, Tailwind preset, CSS, classes). A Phoenix app also gets Prism's components as function components; see [Use it in a Phoenix app](#use-it-in-a-phoenix-app). A React app gets them from `@novasoftwarefoundation/prism-react`; see [Use it in a React app](#use-it-in-a-react-app). An iOS app gets the tokens and the components in SwiftUI from the `prism-swift` package; see [Use it in a SwiftUI app](#use-it-in-a-swiftui-app). An Android app gets them in Jetpack Compose from Maven Central, `org.novasoftwarefoundation:prism-compose`; see [Use it in a Compose app](#use-it-in-a-compose-app). A design tool gets the tokens and an overview of the design; see [Use it in a design tool](#use-it-in-a-design-tool).

## Layout

Prism's look is written once, as a design in Elixir, and generated into code for each target: an app platform, or a design tool. The top of the repository shows the split:

| Folder | What |
|---|---|
| `design/` | Prism's design, a Mix project (`:prism_design`): `lib/tokens.ex` (`Prism.Design.Tokens`), `lib/components.ex` (`Prism.Design.Components`, which takes the tokens and is the whole design), `config/config.exs` (the design module and the folder of each target), and its checks: the 0.1.7 golden test, the version check, the font roles, the typography, the components; and [the compare](#the-compare) (`test/compare/`). |
| `generator/` | The generic part, a Mix project of its own (`:prism_generator`): the design format (`lib/schema.ex`, with components in `lib/schema/components.ex`), the header of generated files (`lib/header.ex`), the web target (`lib/web.ex`, its templates in `lib/web/`, the component mechanics in `lib/web/components.ex`, the class names in `lib/web/classes.ex`, and the components' markup in `lib/web/elements.ex`), the Phoenix components (`lib/phoenix.ex`, `Prism.Generator.Phoenix`), the React target (`lib/react.ex`, `Prism.Generator.React`), the Swift target (`lib/swift.ex`, `lib/swift/`) and the Kotlin target (`lib/kotlin.ex`, `lib/kotlin/`), which share the look layering (`lib/looks.ex`), the design-tool target (`lib/design_tools.ex`, `Prism.Generator.DesignTools`, with the overview in `lib/design_tools/overview.ex`), and `mix prism.gen` (`lib/mix/tasks/prism.gen.ex`). It knows nothing about Prism's values. |
| `targets/web/` | The npm package `@novasoftwarefoundation/prism`: `package.json`, the generated `tailwind.preset.js`, `css/base.css` and `css/components.css`, and `fonts/`. |
| `targets/react/` | The npm package `@novasoftwarefoundation/prism-react`: `package.json`, `tsconfig.json`, the generated components in `src/`, and their tests in `test/`. |
| `targets/swift/` | The Swift package `Prism`, released as the `prism-swift` repository: the generated `Package.swift` and `Sources/Prism/` (the tokens, the looks and one file per component), with a hand-written `README.md` and `LICENSE`. |
| `targets/kotlin/` | The Android library `org.novasoftwarefoundation:prism-compose`, released to Maven Central: the generated `settings.gradle.kts`, `build.gradle.kts` and `src/main/kotlin/` (the tokens, the looks and one file per component), with a hand-written `gradle.properties` (the Maven group and the POM) and `README.md`. |
| `targets/design-tools/` | Files for design tools, attached to each release: the generated `tokens.json` (DTCG), `tokens.css` (CSS custom properties) and `overview.svg`, and their checks (`package.json`, `test/`). |
| `targets/webflow/` | The Webflow Designer Extension "Prism tokens", hand-written, which writes `tokens.json` into a site's variables; its bundle is attached to each release. |

`design/` depends on `generator/` with `{:prism_generator, path: "../generator"}`; there is no Mix project at the root. Decisions are in `docs/adr/`: [0001: design format](docs/adr/0001-design-format.md), [0002: Prism's design](docs/adr/0002-prism-design.md), [0003: Phoenix components at compile time](docs/adr/0003-phoenix-components.md), [0004: React components](docs/adr/0004-react-components.md), [0005: files for design tools](docs/adr/0005-design-tools.md), [0006: button looks](docs/adr/0006-button-looks.md), [0007: spinner sizes and progress](docs/adr/0007-spinner-sizes-progress.md), [0008: a state the app sets outweighs the pointer and the focus](docs/adr/0008-app-state-over-interaction.md), [0009: the Swift target](docs/adr/0009-swift-target.md), [0010: the text field's prefix](docs/adr/0010-text-field-prefix.md), [0011: the image picker](docs/adr/0011-image-picker.md) and [0013: an emphasis per font, a weight per family](docs/adr/0013-emphasis-per-family.md), [0014: the Webflow Designer Extension](docs/adr/0014-webflow-designer-extension.md), [0015: the Kotlin target](docs/adr/0015-kotlin-target.md) and [0017: native-only components, the navigation bar and tabs](docs/adr/0017-native-only-components.md).

## Change the design

Optional per-input debounce metadata is described in
[ADR 0012](docs/adr/0012-semantic-input-metadata.md). `text_field` and `text_area`
declare `debounce_ms`: integer milliseconds 1..2147483647. Prism validates this
semantic data; the containing Form consumer submits the form once the input has
been unchanged for `debounce_ms`. With absence/null/nil the form doesn't submit
automatically: the user submits it.

```elixir
Prism.Generator.InputMetadata.validate!(
  Prism.Design.Components.__schema__(), :text_field, %{debounce_ms: 500}
)
```

React consumers import `textFieldInputMetadata({ debounceMs: 500 })`
and `TextFieldInputMetadata` from `@novasoftwarefoundation/prism-react`.
Swift consumers construct `try PrismTextFieldInputMetadata(debounceMs: 500)`
or decode that Codable type from snake_case input metadata. Kotlin consumers
construct `PrismTextFieldInputMetadata(debounceMs = 500)` or read it with
`PrismTextFieldInputMetadata.from(values)` from parsed snake_case values. Text areas have the
corresponding `TextArea` APIs. These data types belong in the Form's input model;
they do not change styled field APIs or submit forms by themselves.

`targets/web/tailwind.preset.js`, `targets/web/css/base.css`, `targets/web/css/components.css`, `targets/react/src/`, the three files in `targets/design-tools/`, `targets/swift/Package.swift` and `targets/swift/Sources/`, and `targets/kotlin/settings.gradle.kts`, `targets/kotlin/build.gradle.kts` and `targets/kotlin/src/` are generated: don't edit them by hand. Change `design/lib/tokens.ex` (tokens) or `design/lib/components.ex` (components), then regenerate and commit the result. An app adjusts a component through the component's own API, never by editing a generated file.

```sh
cd design
mix deps.get
mix prism.gen   # writes every target: ../targets/web (the preset and the CSS), ../targets/react/src, ../targets/design-tools, ../targets/swift and ../targets/kotlin
mix test
```

`mix test` includes a golden test (`design/test/golden_test.exs`): the generated files must equal prism 0.1.7, with the component classes renamed by the test's table of 0.1.7 → 0.2.0 classes, apart from each file's header line and the reviewed diff in `design/test/golden/0.1.7.diff`. CI runs `mix prism.gen --check`, which fails when a committed file differs from what the design generates.

## Use it in a Phoenix app

An Elixir app reads the design itself, so it needs no generated files: a module of the app's own gets one function component per design component while the app compiles. The app depends on the design, from the `design/` folder of this repository, and on Phoenix LiveView:

```elixir
# mix.exs
defp deps do
  [
    {:prism_design,
     git: "https://github.com/novasoftwarefoundation/prism.git", tag: "v0.8.0", subdir: "design"},
    {:phoenix_live_view, "~> 1.1"}
  ]
end
```

The design brings the generator with it. An app that adds LiveView after its first compile has a build of the generator without `Prism.Generator.Phoenix`; rebuild it once with `mix deps.compile prism_generator --force`.

```elixir
defmodule MyAppWeb.Prism do
  use Prism.Generator.Phoenix, design: Prism.Design.Components
end
```

```heex
<MyAppWeb.Prism.button variant={:primary} tone={:danger} loading={@saving} phx-click="save">
  Save
  <:icon><span class="hero-check"></span></:icon>
</MyAppWeb.Prism.button>

<MyAppWeb.Prism.field invalid={@errors != []}>
  <:label for="email">Email</:label>
  <MyAppWeb.Prism.text_field id="email" name="email" invalid={@errors != []} />
  <:error_message :for={error <- @errors}>{error}</:error_message>
</MyAppWeb.Prism.field>

<MyAppWeb.Prism.tag tone={:success}>Done</MyAppWeb.Prism.tag>

<MyAppWeb.Prism.button variant={:plain} padded={false} icon_position={:end}>
  Next
  <:icon><span class="hero-arrow-right"></span></:icon>
</MyAppWeb.Prism.button>
```

- **Axes** (`variant`, `tone`, `size`, `status`, a text area's `editor`) are atom attributes with the design's values (a spinner's `size` an integer), so Phoenix warns at compile time about `variant={:primray}`, and a value it can't check then (from an assign) fails when it renders. Without one, an axis has the design's default: a button's tone is accent and a spinner's size 24 (no class), a tag's tone is `:accent`, a message bar's `:info`, a step's `:incomplete`. A button's `variant` and a spinner's color have no default. A text area's `editor` is `:plain`, or `:rich_text` (16px on every side) for the box around the app's rich-text editor. A text area with `editor={:rich_text}` is a `<div>` with the text area's classes around its inner block, the app's rich-text editor: its toolbar goes inside the box, and its editing surface takes the class `prism-text-area__editor` (`<trix-editor class="prism-text-area__editor">`); `disabled` on that surface disables the box. The wrapper takes its own attributes only: `disabled`, `value` and the textarea's own attributes (`rows`, `placeholder`, `name`, …) fail when it renders, since they are the editor's; a plain text area fails on an inner block, since its content is its `value`.
- **Spinners** ([ADR 0007](docs/adr/0007-spinner-sizes-progress.md)): `size` is an integer, the spinner's px: `16`, `20`, `24` (the default) or `32` (`size={16}`). `progress`, a number from 0 to 100 or `nil`, shows a light grey ring (white at 20% on the inverse spinner) with an arc in the spinner's color as long as the value (clamped to 0..100), with `role="progressbar"` and the ARIA values; the spinner keeps turning. Name it with `aria-label` (or `aria-labelledby`): `<MyAppWeb.Prism.spinner progress={@upload.progress} aria-label="Uploading" />`. A loading button's spinner is 20px.
- **Buttons** ([ADR 0006](docs/adr/0006-button-looks.md)): the variants are `:primary`, `:secondary`, `:plain`, `:link`, `:text`, `:soft` (the tone's light color behind its color) and `:icon` (an icon only, 24×24; give it an `aria-label`). A tone (`:success`, `:warning`, `:danger`, `:neutral`, `:highlight`) colors a primary button's background and the others' text and border; `:soft` has no look with `:neutral` or `:highlight`. `size` is `:regular` (the default, no class) or `:small` (16px text, padding 8px 12px, a 16px icon), with every variant and tone. `padded` (default `true`) makes a plain or text button as tall as a primary one of its size beside it; `padded={false}` fits it to its text.
- **States the app sets** are boolean attributes: `loading`, `invalid`, `disabled`, `checked`. On a form control, `disabled` and `checked` set the element's own attribute; elsewhere a state adds its class (`prism-radio--disabled`). An invalid text field, text area or select's field also gets `aria-invalid="true"`. A field's label and error message reach a screen reader with the control when the app links them: `for` on the label, and `aria-describedby` on the control with the error message's `id`. A select's `aria-*` attributes go on its field, the `<button>`, which gets the id `<id>-field` from the select's `id`: name it with `aria-labelledby="<label's id> <id>-field"`, so it is read with its choice (`for` would name it by the label alone). The browser's states (pressed, hovered, focused) need nothing.
- **Parts** follow the design's order: the label is the inner block, the icon a `<:icon>` slot (with it, the button gets `prism-button--with-icon`), and the spinner shows while `loading`. The icon goes at the start of the label, or at its end with `icon_position={:end}`; start and end follow the text's direction. Any other value warns at compile time and fails when it renders, as `as` does. A text field takes a `<:prefix>` before its text, a currency symbol or the app's own picker ([ADR 0010](docs/adr/0010-text-field-prefix.md)): it is then a `<div>` with the text field's classes around the prefix and the `<input>`, which gets the other attributes (`name`, `phx-*`) and `disabled`. Adding or removing the prefix on a field that is on screen swaps its element, so the input loses its focus: give a field that may get a prefix one from its first render.
- **Image pickers** ([ADR 0011](docs/adr/0011-image-picker.md)): `shape` is `:rectangular` (the default) or `:round`. The app puts its image (or its placeholder) in `<:preview>` and its own button in `<:button>`, with the variant it picks: primary while there is no image, secondary with one. The file input is the app's: keep it focusable and visually hidden (`sr-only`, not `hidden`), so a keyboard reaches the picker, and give it the focus style you want.

  ```heex
  <MyAppWeb.Prism.image_picker shape={:round}>
    <:preview><img src={@photo_url || ~p"/images/placeholder.svg"} alt="" /></:preview>
    <:button>
      <label>
        <MyAppWeb.Prism.button as="span" variant={if @photo_url, do: :secondary, else: :primary}>
          Choose
        </MyAppWeb.Prism.button>
        <.live_file_input upload={@uploads.photo} class="sr-only" />
      </label>
    </:button>
  </MyAppWeb.Prism.image_picker>
  ```
- **Adjusting**: `class` adds the app's classes after the component's own, and other attributes (`id`, `phx-*`, `type`, `name`, …) go on the element. A button's element is `as`: `"button"` by default, or `"a"`, `"span"` or `"div"` when the app wraps it in its own action; any other value warns at compile time and fails when it renders. What a component does stays in the app.

`Prism.Generator.Phoenix` exists only when the app has Phoenix LiveView (`~> 1.1`); the design itself has no Phoenix. The class names come from the same functions as `components.css`, so the components and the CSS can't drift apart, and a design change reaches the app with the dependency bump: Mix recompiles the module. Its moduledoc lists each component's element and slots.

## Use it in a React app

A React app installs the components and the CSS, at the same version (the CSS package is a peer dependency):

```sh
npm install @novasoftwarefoundation/prism-react @novasoftwarefoundation/prism
```

```css
/* the app's main stylesheet */
@import "@novasoftwarefoundation/prism/css/base.css";
@import "@novasoftwarefoundation/prism/css/components.css";
```

```tsx
import { Button, Field, Tag, TextField } from "@novasoftwarefoundation/prism-react";

<Button variant="primary" tone="danger" loading={saving} icon={<CheckIcon />} onClick={save}>
  Save
</Button>

<Field label="Email" labelProps={{ htmlFor: "email" }} errorMessage={errors[0]} invalid={errors.length > 0}>
  <TextField id="email" name="email" invalid={errors.length > 0} />
</Field>

<Tag tone="success">Done</Tag>
```

The props follow the same rules as the Phoenix components: axes are props typed from the design (TypeScript rejects `variant="primray"`, and from untyped JavaScript any other value throws when it renders), with the design's defaults; `padded` is a boolean prop (default `true`); a spinner's `size` is a number (`size={16}`) and `progress` a number from 0 to 100 (anything else that isn't a number throws when it renders); the app's states are boolean props; parts come in the design's order (`children` is the label, `icon` adds `prism-button--with-icon` and goes at the start of the label, or at its end with `iconPosition="end"`, and any other value throws when it renders; the spinner shows while `loading`); `className` appends, and the other props and the ref go on the element. A `Field` names the text field, text area or select inside it for screen readers: the control gets `aria-labelledby` from the field's label and `aria-describedby` from its error message, and an invalid control `aria-invalid`; the app's own attributes win, and `useFieldControl()` gives a control of the app's own the same attributes. The package's README ([targets/react/README.md](targets/react/README.md)) has the details. The components are generated into `targets/react/src/` and built with `tsc` into ES modules and type declarations; React 18 and 19 work.

## Use it in a SwiftUI app

An iOS app (iOS 26 or later) or a macOS app (macOS 26 or later) depends on the Swift package `Prism`, from the `prism-swift` repository at Prism's version:

```swift
.package(url: "https://github.com/novasoftwarefoundation/prism-swift.git", exact: "0.8.0")
```

```swift
import Prism

Button("Save", action: save)
    .buttonStyle(.prism(.primary, tone: .danger, loading: saving))

PrismField(focused: emailFocused, invalid: error != nil, label: Text("Email"), errorMessage: error.map(Text.init)) {
    TextField("", text: $email)
        .focused($emailFocused)
        .prismTextField(focused: emailFocused, invalid: error != nil)
}

ProgressView(value: 0.4).progressViewStyle(.prism(.accent, size: .size32))
PrismTag(tone: .success) { Text("Done") }
```

Each component takes SwiftUI's own form ([ADR 0009](docs/adr/0009-swift-target.md)): a `ButtonStyle` for the button, a `ProgressViewStyle` for the spinner, a `ToggleStyle` for the checkbox, a modifier for the text field and the text area, a modifier on the system's `TabView` for the navigation bar (`.prismNavigationBar()`, the selected item's tint), and a view for the others (`PrismTabs(selection:)` for tabs). The navigation bar and tabs are native only, with no web design yet ([ADR 0017](docs/adr/0017-native-only-components.md)). Axes are enums of the design's values (`.primary`, `.danger`, `.size32`) with the design's defaults; flags and the states the app sets are parameters; pressed, disabled and checked come from SwiftUI. A component's looks are data too (`PrismButtonLooks`), laid over each other as the web's CSS does. A look animates and a move in the same update doesn't, except a button's: put `.geometryGroup()` on a Prism button whose place can change. Type follows Dynamic Type on iOS; macOS has none, so there type is at the design's sizes. The package's README ([targets/swift/README.md](targets/swift/README.md)) has the details. The package is generated into `targets/swift/`; CI builds it with `xcodebuild` for the iOS Simulator and for macOS, renders the components on a simulator, and renders them on macOS in light and dark (`swift test` in `design/test/swiftui/`, which keeps the drawings as an artifact).

## Use it in a Compose app

An Android app (Kotlin 2.2 or later, minSdk 23 or later, compileSdk 37.1 with the Android Gradle plugin 9, Compose 1.13 and Material 3 1.5 from the Compose BOM 2026.11.01) depends on the library `org.novasoftwarefoundation:prism-compose`, on Maven Central at Prism's version:

```kotlin
// build.gradle.kts; settings.gradle.kts lists mavenCentral()
dependencies {
    implementation("org.novasoftwarefoundation:prism-compose:0.8.0")
}
```

```kotlin
import org.novasoftwarefoundation.prism.*

PrismButton(
    onClick = save,
    variant = PrismButtonVariant.Primary,
    tone = PrismButtonTone.Danger,
    loading = saving,
) {
    Text("Save")
}

// email is a TextFieldState; the field's label follows its text field's focus.
PrismField(
    invalid = error != null,
    label = "Email",
    errorMessage = error?.let { message -> @Composable { Text(message) } },
) {
    PrismTextField(email, invalid = error != null)
}

PrismSpinner(variant = PrismSpinnerVariant.Accent, size = PrismSpinnerSize.Size32, progress = 0.4f)
PrismTag(tone = PrismTagTone.Success) { Text("Done") }
```

Each component is a composable in Compose's own form ([ADR 0015](docs/adr/0015-kotlin-target.md)): on Compose's `clickable`, `toggleable` and `selectable` for the button, the checkbox and the radio, a `BasicTextField` with a decorator for the text field and the text area, Material's `ExposedDropdownMenuBox` for the select, Material's `NavigationBar` and `PrimaryTabRow` for the navigation bar and tabs (native only, [ADR 0017](docs/adr/0017-native-only-components.md)), and a box for the others. Axes are enum classes of the design's values (`PrismButtonVariant.Primary`, `PrismSpinnerSize.Size32`) with the design's defaults; flags and the states the app sets are parameters; pressed, hovered and focused come from the `interactionSource`, disabled from `enabled`. A component's looks are data too (`PrismButtonLooks`), laid over each other as the web's CSS does. Type follows the user's font size (sp): a box that holds text grows with it. The library's README ([targets/kotlin/README.md](targets/kotlin/README.md)) has the details. The library is generated into `targets/kotlin/`; CI builds it with Gradle, renders its components at 200% font size, and checks its Maven Central bundle.

## Use it in a design tool

`targets/design-tools/` holds three files, generated from the design and attached to each release:

| File | What |
|---|---|
| `tokens.json` | Every token in the [W3C Design Tokens (DTCG) format 2025.10](https://www.designtokens.org/tr/2025.10/format/), with no tool-specific fields: colors, font families and weights, font sizes and line heights, typography, spacing, heights, radii, shadows and text shadows, each with its DTCG `$type`. A family is the web font (`Nunito`, `Nunito Sans`); its fallback (or `"web": "system"`) and its iOS and Android binding (the system font) are under `$extensions.prism`. The code family of `mono`, `monosmall` and `monomedium` is the system's monospaced font, which has no one name: here it is `Menlo`, the one every Mac has, and `monospaced: true` ([ADR 0005](docs/adr/0005-design-tools.md), decision 5). |
| `tokens.css` | The same tokens as CSS custom properties on `:root`, named by the same rule: the DTCG path `color.primary` is `--prism-color-primary`. A typography token is the `font` shorthand, a shadow the `box-shadow` (or `text-shadow`) value. The code family is the web's monospaced stack, `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace`. The 50% radius is only here: DTCG has no percent unit. |
| `overview.svg` | Every token drawn (swatches, the fonts and typography in their own fonts, spacing, radii, shadows) and every component's variants and states, as shapes and `<text>`. It opens in a browser as it is, and has no external references. |

[ADR 0005](docs/adr/0005-design-tools.md) records the names and how typography, shadows and font roles are written. `npm test` in `targets/design-tools/` checks the files: `tokens.json` against the DTCG 2025.10 JSON Schema and through [Terrazzo](https://terrazzo.app)'s and [Style Dictionary](https://styledictionary.com)'s parsers, `tokens.css` against the same names, and `overview.svg` as standalone SVG. CI runs it.

The overview names Nunito and Nunito Sans: install them (from `targets/web/fonts/`, or [Google Fonts](https://fonts.google.com/?query=nunito)) before you import it, or its text falls back to another font. Its code text is in Menlo, which macOS has; elsewhere pick a monospaced font for it.

### Import steps

Each step is checked against the tool's documentation (October 2026), not tried by hand.

**Figma** ([variables import](https://help.figma.com/hc/en-us/articles/15343816063383-Modes-for-variables), on the Professional plan or higher):

1. In the Variables view, create a collection, then drag `tokens.json` onto it. Figma makes a variable for each token it supports: colors, `px` dimensions (as numbers) and font families. It names them by path with `/` (`color/primary`).
2. Figma's import leaves out the rest: font weights, the `rem` radius, typography and shadows. For typography and shadows as Figma styles, use a plugin that reads DTCG, such as [Tokens Studio](https://docs.tokens.studio/manage-settings/token-format) in its W3C DTCG format, and check that it reads 2025.10 values (colors and dimensions as objects).
3. Drag `overview.svg` onto the canvas. Figma [turns an SVG into editable layers](https://help.figma.com/hc/en-us/articles/360040028034-Import-files-to-the-file-browser).

**Penpot** ([design tokens](https://help.penpot.app/user-guide/design-systems/design-tokens/)):

1. In the tokens panel, choose Tools, then Import, and pick `tokens.json`. A single file becomes one token set named after the file; the tokens keep their paths (`color.primary`). Colors, dimensions, font families and weights, typography and shadows are all token types Penpot has.
2. Penpot has read DTCG with values as text so far (`"#4272EF"`, `"16px"`). Its current resolver reads the 2025.10 color objects but not the dimension objects (`{"value": 16, "unit": "px"}`), so sizes, typography and shadows may show as errors; a newer resolver on Penpot's main branch reads them. Check after importing.
3. [Insert](https://help.penpot.app/user-guide/designing/layers/#images) `overview.svg` with the image tool (K), or drag it onto the viewport.

**pen.dev** ([variables](https://docs.pen.dev/core-concepts/variables)):

1. Attach `tokens.css` in the AI agent and ask it to create variables from it. pen.dev has color, number and string variables, so it takes the colors, sizes and font families; typography and shadows have no variable type there.
2. Import `overview.svg` with [Import Image or SVG](https://docs.pen.dev/core-concepts/import-and-export) (below the Rectangle tool, or File > Import); an SVG becomes editable layers.

**Paper** ([tokens](https://paper.design/docs/tokens)):

1. Connect your agent to Paper through its [MCP server](https://paper.design/docs/mcp), point it at `tokens.css`, and ask it to create Paper tokens from the CSS variables. Paper has tokens for colors, radii, spacing, font families, weights, sizes and line heights; it has none for typography or shadows yet.
2. Copy the source of `overview.svg` and [paste it](https://paper.design/docs/svg) into the file (⌘V).

**Webflow** ([ADR 0014](docs/adr/0014-webflow-designer-extension.md)): the Designer Extension "Prism tokens" writes `tokens.json` into a site's variables with one click. It updates the site's variables by name and adds the missing ones to the same collection; typography and shadows have no Webflow variable and are skipped. Each release attaches it as `prism-tokens-webflow.zip`; [targets/webflow/README.md](targets/webflow/README.md) says how to install it in a workspace and apply a release. `npm test` in `targets/webflow/` runs it against a fake of the Designer API, and CI runs it and builds the bundle.

## The generator

- The schema turns a design into plain data, `__schema__/0`, whose shape is documented in `Prism.Generator.Schema`. The targets read only that data, never the schema's internals; a test checks that no other file calls into the schema.
- A component's look is shared by every target. Each target's mechanics (for the web: display, cursors, focus outlines, keyframes, the check mark) are in the generator, and a value that really differs per platform is a `web:`, `ios:` or `android:` binding in the design; see ADR 0001, decision 3.
- `mix prism.gen` generates every target named in the config (today `web`, `react`, `design_tools`, `swift` and `kotlin`), puts a `Prism.Generator.Header` line on each file, and never overwrites a file that doesn't start with exactly that line. It removes a left-over file, which no target generates now (a renamed or removed component's), and `--check` fails on one. Only a regular file, not a link, of a type the targets write, in a folder a target writes into (not the folders below it), that starts with exactly the header is left over; everything else there stays, such as a `package.json` or a note that mentions the header. A target may name source folders, below which a left-over generated file is found at any depth (the Kotlin library's `src/main/kotlin`, so a renamed package leaves no sources behind). A target may also copy a file (the Swift package's fonts, when the design binds iOS to named fonts): a copy has no header and is written byte for byte, and `--check` compares its bytes. In a folder a target copies into (it names them, also while it copies nothing), any file that no target copies now is left over too, and a linked copy folder fails the task. A later target adds a module and its templates, not a task.
- `Prism.Generator.Phoenix` is no file target: an app's module `use`s it and gets its components at compile time (ADR 0003). Phoenix LiveView is an optional dependency of the generator; CI compiles the generator without it too (`mix compile --no-optional-deps`). The web target, the Phoenix components and the React target share `Prism.Generator.Web.Classes` for class names, and the two kinds of components share `Prism.Generator.Web.Elements` for their markup.
- The generator gets the design only from the config, never by naming it. It compiles and tests on its own, without `design/`, so a reference to Prism's design fails its build. CI also checks that it mentions none of Prism's values.
- Its tests use neutral example designs: `generator/test/support/example_design.ex`, whose files they compare with reviewed fixtures in `generator/test/fixtures/`, and `example_components.ex`, one component of every kind, which they render through `Prism.Generator.Phoenix` and check against its CSS. Its React components are a fixture package too, `generator/test/fixtures/react/`, whose `npm test` type-checks them and renders them against the example's CSS (`generator/test/fixtures/example_components/`). Its Swift packages are fixtures as well, `generator/test/fixtures/swift/components/` and `…/design/`, which CI builds with `xcodebuild`, and so are its Kotlin libraries, `generator/test/fixtures/kotlin/components/` and `…/design/`, which CI builds with Gradle.
- Its `mix test` needs Node (`nodejs` in `.tool-versions`): a test loads the generated preset in plain Node.
- **Moving it to its own repository:** move `generator/` out as it is, and change one line in `design/mix.exs` from `path: "../generator"` to a git or Hex dependency.

## The compare

The same screen, a component of every kind (every button variant and tone, disabled and loading, a field with its label and error message, the text field with and without a prefix, the text area, the select, the checkbox, the radio group, the spinners, the tags, the message bars, the step indicators and the image picker), on Android, iOS and the web, at the default text size and at the largest. One command makes it from the checkout:

```sh
design/test/compare/compare.sh                 # all three, into design/test/compare/out
design/test/compare/compare.sh --only web /tmp/compare
open design/test/compare/out/index.html        # the six images side by side
```

| Image | Target | Size |
|---|---|---|
| `compare-android-100.png`, `compare-android-200.png` | Compose on the JVM (Robolectric with Android's own graphics), `design/test/compose`'s `CompareScreenTest` | font size 100% and 200% |
| `compare-ios-default.png`, `compare-ios-ax5.png` | SwiftUI on the iOS Simulator, `design/test/swiftui`'s `CompareScreenTests` | Dynamic Type Large and AX5 |
| `compare-web-100.png`, `compare-web-200.png` | The React components with the web package's CSS in Chrome, `design/test/compare/web.mjs` | zoom 100% and 200% |

Each is a 393-wide screen at 3 pixels a point, dp or CSS pixel; on the web a dashed line marks the screen's edge, so what runs past it shows. It needs what CI's jobs for each target need: for Android, Gradle 9.9.2 (`gradle` on the `PATH`), JDK 17 (`JAVA_HOME`) and the Android SDK with the 37.1 platform (`ANDROID_HOME`); for iOS, Xcode and the simulator `IOS_SIMULATOR` (default `iPhone 17`); for the web, Node and Google Chrome (`CHROME`, or found). The page shows only the images its run made: `--only web` after a full run shows Android and iOS as not made, rather than an earlier commit's images (`design/test/compare/compare-test.sh`, in CI). The two tests make images and check nothing: they are skipped unless `PRISM_COMPARE` names the folder, so CI's checks compile them but don't run them. Each release gets the same images, so the last release's are there to compare with. The workflow Compare (`.github/workflows/compare.yml`) starts when Release succeeds for a version tag, as the publish workflows do, and checks that Release run with `.github/release-run.mjs`. Then `compare-android`, `compare-ios` and `compare-web` make the images at the tag's commit, one target each, with `compare.sh --only <target>`. They run in jobs that can only read and hold no secret, and each gives its artifact's id and the images' digest. `attach`, the only job that can write, builds nothing: it downloads each artifact by its id, stops unless its digest is that job's, and attaches the six `compare-*.png` files to the GitHub release. Release and the publish workflows never wait on it, so a failed compare leaves the release and its packages as they are. Use **Re-run failed jobs** on the Compare run, or start it by hand with the released version (`gh workflow run compare.yml -f version=X.Y.Z`).

## Swift validation in CI

Swift builds, simulator tests and the macOS render run when their tested inputs or environment have no matching successful validation record. CI always runs the generator tests and checks generated files first. Thus a design/generator change that changes Swift must update the committed package or fixtures; stale output cannot use a prior Swift pass. A design change with identical Swift output needs no second simulator run.

The fingerprint covers all tracked files in `targets/swift/` (except its README, license and gitignore), `generator/test/fixtures/swift/`, and `design/test/swiftui/`, plus the tool versions, CI/release workflows and validation scripts/tests. Added/deleted files count too. Runner image/OS/architecture, exact Xcode build, Node version, simulator runtime build and selected iPhone type also belong to the fingerprint. Version metadata, web/React-only changes and documentation outside those inputs leave it unchanged.

A matching record can be reused across an internal PR, branch promotion and release tag. CI verifies the artifact digest and its full input/environment manifest, the same repository and CI/release workflow paths, the original successful run/attempt, and that the original Swift build/render steps actually ran and passed. Fork evidence and records from skipped, failed, in-progress or unrelated runs are refused. A reused job links the original run in its summary and does not issue a new test record. This keeps the evidence tied to the run that actually executed the suite.

Records are retained for 30 days. Missing, expired, corrupt or inaccessible evidence runs the full suite; lookup problems never count as a pass. The macOS job still selects/identifies its environment on a cache hit, but skips the expensive builds and simulator tests. A changed environment or validation implementation requires a new full run.

## Publish

Install Prism from npm. The repository root is no longer the package (it lives in `targets/web/`), so installing from git or linking to files at the root of the repository no longer works.

Releases are started by pushing a version tag after the release commit reaches `main`:

```sh
git tag -a vX.Y.Z -m "Prism vX.Y.Z"
git push origin vX.Y.Z
```

Before tagging, bump the version in `design/mix.exs`, `targets/web/package.json`, and both the version and Prism peer dependency in `targets/react/package.json`. Update React's lockfiles with `cd targets/react && npm install --package-lock-only && ../../.github/react18.sh --update`, then regenerate and commit the design output. Follow the normal `spec` → `develop` → `main` review and merge flow before tagging.

`.github/workflows/release.yml` (Release) runs the full CI suite at the tag and builds every package, in jobs that can only read and hold no secret. It requires the tagged commit to be on `main`, checks all versions, verifies generated output and both npm package file lists, and publishes nothing but the GitHub release:

1. `npm-packages` packs `targets/web/` and `targets/react/` (`.github/release-prepare.mjs`). `webflow` builds the Webflow Designer Extension's bundle, `prism-tokens-webflow.zip`. `maven-bundle` builds `targets/kotlin/` at the tag's version with Gradle into the bundle Maven Central requires (`.github/kotlin-release.sh --bundle`), and checks it. Each passes its files on as an artifact, with the artifact's id and their digest as its outputs.
2. `release`, the only job that can write, builds nothing. It downloads each of those artifacts by its id and stops unless its digest is that job's, so no other job of the run can put other files in their place, and checks the zip's file list and the bundle. It creates the GitHub release and attaches `tokens.json`, `tokens.css`, `overview.svg`, `prism-tokens-webflow.zip`, the Kotlin bundle, `prism-compose-X.Y.Z-bundle.zip`, and `release.json`: the tag, its commit, the bundle's digest and each npm file's sha256. Then it hands the npm packages and the Kotlin bundle on to the publish workflows as one artifact, `prism-release`, kept 90 days. The publish workflows check that artifact against `release.json` on the GitHub release, never against anything inside the artifact: only this job can write `release.json` and the other files on the release, while any job of the run, third-party code included, can upload an artifact. The one other job that can write a release, `attach` in Compare ([The compare](#the-compare)), uploads only the six `compare-*.png` files. `release-workflow.test.mjs` pins that job: its permissions (`contents: write` only), its runner (`ubuntu-latest`), its needs, and its five steps, each with exactly its keys and environment. The three downloads are pinned at one `actions/download-artifact` commit, and the digest check's and the upload's commands are pinned word for word. Only the upload step has the token. The test fails on any change to these, and on any secret anywhere in `compare.yml`.

Each target is published by a workflow of its own, which starts when Release succeeds for a version tag (`workflow_run`), so a failed target leaves the others as they are. Before anything else, `.github/release-run.mjs` finds the Release run and checks it: a run of `release.yml` in this repository, started by the tag's push, a success, at the commit the tag points at. Then the workflow checks out that commit and publishes what that run built, never a build of its own:

- **Publish npm** (`publish-npm.yml`) publishes the packages in `prism-release`, web then React, with npm trusted publishing (`id-token: write`, no token). `.github/release-publish.mjs` stops unless the folder holds exactly the files `release.json` names, each with its sha256, for the tag and commit, then unless each package's sha1 is its manifest's and its version the tag's, waits for npm's processing to finish and verifies the hashes npm has.
- **Publish Swift** (`publish-swift.yml`) mirrors the tag's tracked `targets/swift/` files into `prism-swift` with `.github/swift-release.sh`, committing and pushing the branch and tag atomically, with the deploy key `PRISM_SWIFT_DEPLOY_KEY`. The package is the tag's files, which Release checked.
- **Publish Maven Central** (`publish-maven-central.yml`) holds the four Maven secrets and runs no build (no Gradle, no JDK, no Android SDK). It takes the bundle from `prism-release` and its digest from `release.json` on the GitHub release, after it checked that file's tag and commit, and `.github/kotlin-release.sh vX.Y.Z <bundle>` stops unless the bundle's digest is that one, checks the bundle, signs every file with gpg, uploads it through the Central Publisher Portal (published automatically once it validates), and waits until Central has published it, which takes minutes. While it waits it prints the deployment's state (`PENDING`, `VALIDATING`, `VALIDATED`, `PUBLISHING`) and the minutes since the upload whenever the state changes, and every 5 minutes while it stays the same. It reads the repository secrets `MAVEN_CENTRAL_USERNAME`, `MAVEN_CENTRAL_PASSWORD`, `MAVEN_SIGNING_KEY` and `MAVEN_SIGNING_KEY_PASSWORD`, and fails first, with the secret's name, when one is missing.

The publish workflows don't start on `release: published`: a release the workflow token creates starts no other workflow. Release and each publish workflow have a concurrency group of their own that queues every run (`queue: max`), so a later run never cancels one that is waiting.

Stable tags use `vX.Y.Z` and npm's `latest` dist-tag. Release candidates use `vX.Y.Z-rc.N`, npm's `next` dist-tag and a GitHub prerelease. Candidates do not move `latest`. On Maven Central, which has no dist-tags, a candidate is the version `X.Y.Z-rc.N`, which Gradle and Maven order before `X.Y.Z`; like every version there, it stays.

### One-time release setup

- On each npm package (`@novasoftwarefoundation/prism` and `@novasoftwarefoundation/prism-react`), configure GitHub Actions trusted publishing: owner `novasoftwarefoundation`, repository `prism`, workflow filename `publish-npm.yml`, no environment restriction. Enable publishing for that trusted publisher. Moving from the single `release.yml` workflow: add `publish-npm.yml` as a second trusted publisher beside the existing `release.yml` one (npm allows up to 10), so neither workflow is refused while the change reaches `main`; remove the `release.yml` entry once the first release from the new workflows has published to npm, so a `release.yml` token can no longer publish. Publish npm's job uses `id-token: write`; no npm token secret is needed. The pinned Node version includes a compatible npm CLI (11.5.1 or later).
- Create a write-enabled deploy key on `novasoftwarefoundation/prism-swift` only. Store its private half in the `novasoftwarefoundation/prism` Actions secret `PRISM_SWIFT_DEPLOY_KEY`. The workflow pins the SSH host keys from GitHub's HTTPS metadata API and removes the temporary private key when the step ends.
- GitHub's workflow token creates the Prism release/assets with `contents: write`, in Release's `release` job only. The publish workflows read the Release run and its artifact with `actions: read`.
- Maven Central: the namespace `org.novasoftwarefoundation` is verified in the [Central Publisher Portal](https://central.sonatype.com/) with a DNS TXT record on `novasoftwarefoundation.org`. Four Actions secrets on `novasoftwarefoundation/prism` hold the credentials: `MAVEN_CENTRAL_USERNAME` and `MAVEN_CENTRAL_PASSWORD`, the two parts of a Portal user token (it expires: generate a new one before it does), and `MAVEN_SIGNING_KEY`, the ASCII-armored secret key that signs the files, with its passphrase in `MAVEN_SIGNING_KEY_PASSWORD`. The key is RSA 4096, signing only, fingerprint `24270AF8F9E30AD3EDF7A0B0F9156907F9CCAC8D`, published on `keyserver.ubuntu.com`, where Central and apps verify the signatures.

### Failed or partial releases

Check the failed step first. Each target is published apart from the others, so publish only the one that failed, in one of two ways:

- **Re-run the failed publish run** (Actions → Publish npm, Publish Swift or Publish Maven Central → the run → Re-run jobs). It publishes from the same Release run.
- **Start the publish workflow by hand** (Actions → the workflow → Run workflow, or `gh workflow run publish-npm.yml -f version=X.Y.Z`; `publish-swift.yml` and `publish-maven-central.yml` alike) with the released version, `X.Y.Z` or `X.Y.Z-rc.N`. It finds the newest successful Release run of the tag `vX.Y.Z` at the tag's commit and publishes what that run built. It fails when there is none, and when that run's `prism-release` artifact is gone (after 90 days): release a patch version then.

When Release itself failed, use **Re-run failed jobs** on it: once it succeeds, the publish workflows start again. Never use "Re-run all jobs" on a Release run, and never re-run a Release that succeeded: a run keeps its artifacts across attempts, and every artifact name a repeated job uploads (`prism-npm-packages`, `prism-tokens-webflow`, `prism-compose-bundle`, `prism-release`) is already taken, so that attempt fails, and a failed run is no longer found to publish from by hand. To publish one target again after a successful Release, re-run that publish run or start that publish workflow by hand with the version, as above. Each publish is safe to run again. Published npm versions are reused only when their hashes match the prepared packages. An existing Swift tag must contain exactly the expected tracked files and belong to its main branch. A version Maven Central already has is not uploaded again; a deployment Central refused (`FAILED`) is shown in the Portal with its reasons. Existing GitHub releases receive the tag's assets again. Nothing moves or deletes a published version tag. If npm accepted an upload but is still processing it, wait for processing to finish before rerunning; do not submit another upload manually. Fix incorrect published content in a new patch version.

The local release checks can be run without publishing:

```sh
npm ci --prefix .github   # the YAML parser of the workflow guard
node --test .github/release-version.test.mjs .github/release-publish.test.mjs .github/release-run.test.mjs .github/release-workflow.test.mjs .github/kotlin-release.test.mjs
# The Maven Central bundle, unsigned and not uploaded (Gradle, JDK 17 and the Android SDK),
# into an empty folder, then its check and its digest:
.github/kotlin-release.sh --bundle X.Y.Z /path/to/bundle
.github/kotlin-release.sh --check X.Y.Z /path/to/bundle
.github/kotlin-release.sh --digest /path/to/bundle
# After npm ci in targets/react; choose an existing directory outside the checkout:
RELEASE_TAG=vX.Y.Z NPM_PACKAGES=/path/to/packages node .github/release-prepare.mjs
```

## License

MIT - See LICENSE file for details.

Fonts are licensed under the SIL Open Font License (OFL).
