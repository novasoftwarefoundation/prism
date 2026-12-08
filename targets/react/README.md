# @novasoftwarefoundation/prism-react

Prism's components for React, generated from Prism's design: one component per design component, with props typed from the design.

Part of the [Nova Software Foundation](https://novasf.org) - open source software for science.

The components render the look only: their element, classes and parts. What a component does stays in the app: `onClick` and the other DOM props go on the element.

An iOS app gets the same components in SwiftUI from the Swift package [`prism-swift`](https://github.com/novasoftwarefoundation/prism-swift), at the same version.

## Installation

```bash
npm install @novasoftwarefoundation/prism-react @novasoftwarefoundation/prism
```

The CSS comes from [`@novasoftwarefoundation/prism`](https://www.npmjs.com/package/@novasoftwarefoundation/prism), a peer dependency at the same version: this package ships no CSS of its own. React 18 and 19 work.

## Import the CSS

Import Prism's CSS once, in the app's main stylesheet:

```css
@import "@novasoftwarefoundation/prism/css/base.css";
@import "@novasoftwarefoundation/prism/css/components.css";
```

With Tailwind, also add Prism's preset; see the CSS package's README.

## Use the components

```tsx
import { Button, Field, Tag, TextField } from "@novasoftwarefoundation/prism-react";

export function Profile({ saving, errors, onSave }) {
  return (
    <form>
      <Field
        label="Email"
        labelProps={{ htmlFor: "email" }}
        errorMessage={errors[0]}
        invalid={errors.length > 0}
      >
        <TextField id="email" name="email" invalid={errors.length > 0} />
      </Field>

      <Button variant="primary" tone="danger" loading={saving} icon={<CheckIcon />} onClick={onSave}>
        Save
      </Button>

      <Tag tone="success">Done</Tag>
    </form>
  );
}
```

- **Axes** (`variant`, `tone`, `size`, `status`, a text area's `editor`) are props typed from the design, so TypeScript rejects `variant="primray"`; from untyped JavaScript, a value the axis doesn't have (`size={20}`, `size="16"`) throws when it renders. An axis without a default also takes `null`, as no value. Without one, an axis has the design's default: a button's tone is `"accent"` and a spinner's size `24` (no class), a tag's tone is `"accent"`, a message bar's `"info"`, a step indicator's `"incomplete"`. A button's `variant` and a spinner's color have no default. A text area's `editor` is `"plain"` (the default), or `"rich_text"` for the box around the app's rich-text editor (16px on every side). A text area with `editor="rich_text"` is a `<div>` with the text area's classes around its `children`, the app's rich-text editor: its toolbar goes inside the box, and its editing surface takes the class `prism-text-area__editor`; `disabled` on that surface disables the box. The wrapper takes the `<div>`'s props only, and the ref is the `<div>`: TypeScript refuses `disabled`, `value`, `defaultValue` and the textarea's own props (`rows`, `placeholder`, `name`, …) there, since they are the editor's, and they throw when they render from untyped code. A plain text area refuses `children` the same way, since its content is its `value`. The props are a union on `editor`, exported per member: `PlainTextAreaProps` (the `<textarea>`'s, with its ref) and `RichTextAreaProps` (the wrapper `<div>`'s, with its ref), and a ref of the other element is a type error. A component that wraps the text area takes one member and `Omit`s or `Pick`s from it, not from `TextAreaProps` (`Omit<PlainTextAreaProps, "className">`); an interface extends a member (`interface NotesProps extends PlainTextAreaProps { label: string }`), as it can't extend a union.
- **Buttons**: `variant` is `"primary"`, `"secondary"`, `"plain"`, `"link"`, `"text"`, `"soft"` (the tone's light color behind its color) or `"icon"` (an icon only, 24×24; give it an `aria-label`). A `tone` (`"success"`, `"warning"`, `"danger"`, `"neutral"`, `"highlight"`) colors a primary button's background and the others' text and border; `"soft"` has no look with `"neutral"` or `"highlight"`. `size` is `"regular"` (the default, no class) or `"small"` (16px text, padding 8px 12px, a 16px icon), with every variant and tone. `padded` (default `true`) makes a plain or text button as tall as a primary one of its size beside it; `padded={false}` fits it to its text.
- **Spinners**: `size` is a number, its px: `16`, `20`, `24` (the default) or `32`. `progress`, a number from 0 to 100 (clamped; `null` or `NaN` is none, and anything else that isn't a number, such as `"40"`, throws when it renders), shows a light grey ring (white at 20% on the inverse spinner) with an arc in the spinner's color as long as the value, and adds `role="progressbar"` with the ARIA values; name it with `aria-label` (or `aria-labelledby`), as in `<Spinner progress={progress} aria-label="Uploading" />`. Without it, the spinner turns as it always does. A loading button's spinner is 20px.
- **States the app sets** are boolean props: `loading`, `invalid`, `disabled`, `checked`. On a form control, `disabled` and `checked` set the element's own attribute; elsewhere a state adds its class (`prism-radio--disabled`). The browser's states (pressed, hovered, focused) need nothing.
- **Parts** follow the design's order: `children` is the label, `icon` the icon (with it, the button gets `prism-button--with-icon`), and the spinner shows while `loading`. The icon goes at the start of the label, or at its end with `iconPosition="end"`; start and end follow the text's direction. Any other value throws when it renders, as an `as` the button doesn't know does. A part's element takes attributes through `<part>Props` (`labelProps`, `iconProps`). A `Field` names the text field, text area or select inside it for screen readers: the control gets `aria-labelledby` from the label and `aria-describedby` from the error message, by ids the field makes (or the app's own, in `labelProps` and `errorMessageProps`), and an invalid control `aria-invalid`. The app's own `aria-*` props win; a `Select` gives them to its field, the `<button>`, and its other props to its `<div>`. A control of the app's own takes the same attributes from `useFieldControl(invalid)`. A select's options are `options`, each the attributes of its `<li>` plus `selected`. A text field's `prefix` (a currency symbol, or a picker of the app's) goes before its text: the text field is then a `<div>` with its classes around the prefix and the `<input>`, which takes the other props, the ref and `disabled` (`<TextField prefix="€" name="amount" />`). Giving or removing `prefix` on a mounted field swaps its element, so the input loses its focus, an uncontrolled value and the ref's element: give a field that may get a prefix one from its first render. An image picker takes its image in `preview` and the app's own `<Button>` in `button`, whose variant the app picks (`<ImagePicker shape="round" preview={<img src={url} alt="" />} button={<Button variant="secondary">Change</Button>} />`).
- **Adjusting**: `className` adds the app's classes after the component's own, the other props go on the element (on a radio, on its `<input>`), and so does the ref. A button's element is `as`: `"button"` by default, or `"a"`, `"span"` or `"div"` when the app wraps it in its own action.

The components have no global side effects and need no context provider.

## Generated

The components are generated from Prism's design by `mix prism.gen`, with the same class names as the CSS, and built with `tsc` into ES modules and type declarations. To change one, change the design; see the [repository](https://github.com/novasoftwarefoundation/prism).

## License

MIT - See LICENSE file for details.
