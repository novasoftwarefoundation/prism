# @novasoftwarefoundation/prism

A Tailwind-based UI framework for scientific software.

Part of the [Nova Software Foundation](https://novasf.org) - open source software for science.

## Features

- **Brand-neutral design** - Decoupled from specific branding for maximum third-party adoption
- **Hybrid approach** - Both Tailwind preset (for customization) and ready-made component classes
- **Variable fonts** - Uses Nunito and Nunito Sans variable fonts for optimal typography
- **Easy to adopt** - Drop-in CSS classes for common components
- **iOS too** - The same design for SwiftUI, tokens and components, in the Swift package [`prism-swift`](https://github.com/novasoftwarefoundation/prism-swift) at the same version (since 0.2.0)

## Installation

```bash
npm install @novasoftwarefoundation/prism
```

## Usage

### 1. Configure Tailwind

Add the Prism preset to your `tailwind.config.js`:

```javascript
module.exports = {
  presets: [require("@novasoftwarefoundation/prism/tailwind.preset")],
  content: [
    // your content paths
  ],
};
```

### 2. Import CSS

Import the base and component styles in your main CSS file:

```css
@import "@novasoftwarefoundation/prism/css/base.css";
@import "@novasoftwarefoundation/prism/css/components.css";

@tailwind base;
@tailwind components;
@tailwind utilities;
```

### 3. Use Components

Classes follow BEM: `prism-<component>`, `__<part>` for a part, `--<name>` for a variant or a state the app sets.

```html
<!-- Buttons: a variant, and optionally a tone -->
<button class="prism-button prism-button--primary">
  <span class="prism-button__label">Primary Button</span>
</button>
<button class="prism-button prism-button--secondary">
  <span class="prism-button__label">Secondary Button</span>
</button>
<button class="prism-button prism-button--primary prism-button--danger">
  <span class="prism-button__label">Delete</span>
</button>
<!-- A tone colors a primary button's background, and the others' text and border -->
<button class="prism-button prism-button--secondary prism-button--danger">
  <span class="prism-button__label">Delete</span>
</button>
<!-- Soft: the tone's light color behind its color -->
<button class="prism-button prism-button--soft prism-button--danger">
  <span class="prism-button__label">Delete</span>
</button>
<!-- Small: every variant and tone, 16px text and less padding -->
<button class="prism-button prism-button--primary prism-button--small">
  <span class="prism-button__label">Save</span>
</button>

<!-- Plain and text buttons: --padded lines them up beside a primary button;
     without it, they fit their text -->
<button class="prism-button prism-button--text prism-button--padded">
  <span class="prism-button__label">Cancel</span>
</button>
<button class="prism-button prism-button--text">
  <span class="prism-button__label">Show more</span>
</button>

<!-- A button with an icon: the icon part, and --with-icon for its spacing. The icon
     goes before the label (at its start) or after it (at its end). -->
<button class="prism-button prism-button--primary prism-button--with-icon">
  <img class="prism-button__icon" src="add.svg" alt="" />
  <span class="prism-button__label">Add</span>
</button>
<button class="prism-button prism-button--plain prism-button--padded prism-button--with-icon">
  <span class="prism-button__label">Next</span>
  <img class="prism-button__icon" src="forward.svg" alt="" />
</button>

<!-- An icon only, 24×24 -->
<button class="prism-button prism-button--icon prism-button--with-icon" aria-label="Close">
  <img class="prism-button__icon" src="close.svg" alt="" />
</button>

<!-- A loading button: the spinner (20px) shows only while --loading is set -->
<button class="prism-button prism-button--primary prism-button--loading">
  <span class="prism-button__label">Save</span>
  <span class="prism-spinner prism-spinner--20"></span>
</button>

<!-- Fields: the label follows its control's focus, and the field's invalid state -->
<div class="prism-field">
  <label class="prism-field__label" for="name">Name</label>
  <input id="name" type="text" class="prism-text-field" placeholder="Enter text" />
</div>
<div class="prism-field prism-field--invalid">
  <label class="prism-field__label" for="email">Email</label>
  <input id="email" type="text" class="prism-text-field prism-text-field--invalid" aria-invalid="true" />
  <p class="prism-field__error-message">Required</p>
</div>
<!-- A text field with a prefix: a wrapper with the text field's classes -->
<div class="prism-text-field prism-text-field--with-prefix">
  <span class="prism-text-field__prefix">€</span>
  <input type="text" class="prism-text-field__input" name="amount" />
</div>
<textarea class="prism-text-area" rows="4" placeholder="Enter description"></textarea>

<!-- Radio buttons -->
<div class="prism-radio-group">
  <label class="prism-radio">
    <input type="radio" name="option" class="prism-radio__control" />
    <span class="prism-radio__label">Option 1</span>
  </label>
  <label class="prism-radio prism-radio--disabled">
    <input type="radio" name="option" class="prism-radio__control" disabled />
    <span class="prism-radio__label">Option 2</span>
  </label>
</div>

<!-- Select -->
<div class="prism-select">
  <input type="text" class="prism-select__field" value="Select option" />
  <div class="prism-select__listbox">
    <div class="prism-select__option prism-select__option--selected">Option 1</div>
    <div class="prism-select__option">Option 2</div>
  </div>
</div>

<!-- Spinner: an empty element, drawn in its text color -->
<span class="prism-spinner" role="status" aria-label="Loading"></span>
<span class="prism-spinner prism-spinner--16 prism-spinner--accent"></span>

<!-- Spinner with a progress value (40 of 100): a ring, the arc as long as the value -->
<span class="prism-spinner prism-spinner--32 prism-spinner--progress" aria-label="Uploading"
      role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-valuenow="40">
  <svg viewBox="0 0 100 100" aria-hidden="true">
    <circle class="prism-spinner__track" cx="50" cy="50" r="42" />
    <circle class="prism-spinner__indicator" cx="50" cy="50" r="42" pathLength="100"
            stroke-dasharray="40 100" transform="rotate(-90 50 50)" />
  </svg>
</span>

<!-- Tags -->
<span class="prism-tag prism-tag--accent">
  <span class="prism-tag__label">New</span>
</span>
<span class="prism-tag prism-tag--success">
  <span class="prism-tag__label">Complete</span>
</span>

<!-- Message bars -->
<div class="prism-message-bar prism-message-bar--info">Information message</div>
<div class="prism-message-bar prism-message-bar--success">Success message</div>
<div class="prism-message-bar prism-message-bar--warning">Warning message</div>
<div class="prism-message-bar prism-message-bar--danger">Error message</div>

<!-- Step indicators -->
<span class="prism-step-indicator prism-step-indicator--complete">1</span>
<span class="prism-step-indicator prism-step-indicator--current">2</span>
<span class="prism-step-indicator prism-step-indicator--incomplete">3</span>
```

## Design Tokens

### Colors

Colors have two groups in the preset: the Palette, hues by their tone (`blue-51`, `grey-13`), and the Roles, which name what a color is for (`primary`, `on-surface`). Components use Roles only; an app may use either. A Palette color is the same in both modes; a Role follows the mode (see [Dark mode](#dark-mode)).

| Role | Light | Dark | Usage |
| --- | --- | --- | --- |
| `primary` | `#4272EF` | `#A0B6FF` | Primary actions, links, focus |
| `secondary` | `#FFCF60` | `#FFCF60` | Highlights (the highlight tone, focus on a dark background) |
| `tertiary` | `#FF5E5E` | `#FF8984` | Attention: counters, labels |
| `success`, `warning`, `error` | `#52BA12`, `#F28D15`, `#DB1E1E` | `#67D02E`, `#FFA44A`, `#FFB4AA` | Status |
| `on-accent` | `#FFFFFF` | `#222222` | Text on a filled accent or status color |
| `on-secondary` | `#222222` | `#222222` | Text on `secondary` |
| `primary-container`, `secondary-container`, `tertiary-container`, `success-container`, `warning-container`, `error-container` | `#E3EAFD`, `#FFECC9`, `#FFE9E7`, `#EBFFDF`, `#FFEFDC`, `#FFECEC` | `#003DA9`, `#5B4300`, `#7D0012`, `#1E5200`, `#6C3A00`, `#930008` | Fills behind their color (soft buttons) |
| `surface`, `surface-bright` | `#FFFFFF`, `#FFFFFF` | `#222222`, `#393939` | The page, fields; raised surfaces (a select's list) |
| `surface-container-low`, `surface-container`, `surface-container-high` | `#FAFAFA`, `#F6F6F6`, `#EEEEEE` | `#262626`, `#2A2A2A`, `#303030` | Quiet fills: a field's prefix, a disabled field, hover, tracks |
| `on-surface` | `#222222` | `#E2E2E2` | Text |
| `on-surface-variant` | `#999999` | `#999999` | Muted text, placeholders |
| `outline` | `#CCCCCC` | `#6F6F6F` | Borders |
| `neutral` | `#666666` | `#C6C6C6` | The neutral tone's text |
| `shadow` | `#222222` | `#222222` | Shadows, at low alpha |

The Palette's hues are blue, gold, coral, green, orange, red and grey, each at the tones the Roles use: see `tailwind.preset.js`. Prism has no black: its darkest color is `grey-13` (`#222222`).

### Dark mode

Prism follows the system's or the browser's color scheme by default: in dark mode (`prefers-color-scheme: dark`) the Roles take their dark values. The attribute `data-theme` on `<html>` overrides that, both ways:

| `<html>` | Roles |
| --- | --- |
| no `data-theme` (the default) | light, or dark while the system or browser is in dark mode |
| `data-theme="light"` | light, also in a dark system |
| `data-theme="dark"` | dark, also in a light system |

```html
<html data-theme="dark">
```

- **What follows the mode:** every Role, so every component's CSS (and the Phoenix and React components, which use it), and the preset's Role utilities (`bg-surface`, `text-on-surface`, `bg-primary/20`). The page's `color-scheme` follows too, so the browser's own controls and scrollbars match.
- **What doesn't:** the Palette (`bg-grey-100`, `text-grey-13`), which is the same color in both modes. A screen that should follow the mode uses Roles: give the page `bg-surface text-on-surface`.
- **An app's own `dark:` utilities** follow the same switch: the preset sets Tailwind's `darkMode` to the media query and the attribute (Tailwind 3.4.1 or later, or 4).
- **How:** `css/base.css` holds each Role as a custom property of its RGB channels, `--prism-primary: 66 114 239`, on `:root`, with the dark values under the media query (unless `data-theme="light"`) and under `[data-theme="dark"]`. Import `base.css`, or the components and the Role utilities have no colors. In your own CSS, write a Role as `rgb(var(--prism-primary))`, or `rgb(var(--prism-primary) / 0.2)` with an alpha.

### Typography

Prism uses a two-font system:
- **Nunito** - For larger text (>20px): titles, headings
- **Nunito Sans** - For smaller text (≤20px): body, labels, buttons

Font classes: `font-title0` through `font-title7`, `font-body`, `font-button`, `font-label`, etc.

Code: `font-mono text-mono` (20/24), `font-monomedium text-monomedium` (20/30, beside `text-bodymedium`) and `font-monosmall text-monosmall` (16/24, beside `text-bodysmall`). They are the system's monospaced font at 300, on every target: on the web `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` (SF Mono in Safari, Menlo in the other browsers on macOS, Consolas on Windows, the browser's monospace elsewhere), SF Mono in the Swift package and `FontFamily.Monospace` in the Compose library. No font file is loaded for them.

## Component Classes

### Buttons

| Class | Description |
| --- | --- |
| `prism-button` | Base button (required) |
| `prism-button__label` | The button's label (hidden while loading) |
| `prism-button__icon` | The button's icon |
| `prism-button--primary` | Filled button |
| `prism-button--secondary` | Outlined button |
| `prism-button--plain` | Text only, no background; fits its text without `--padded` |
| `prism-button--link` | Looks like a text link |
| `prism-button--text` | Brand-colored text, minimal styling; fits its text without `--padded` |
| `prism-button--soft` | The tone's light color behind its color, laid out as a primary button |
| `prism-button--icon` | An icon only, 24×24, no padding or background; give it an `aria-label` |
| `prism-button--padded` | With `--plain` or `--text`: as tall as a primary button beside it (15px 16px; 8px 12px with `--small`) |
| `prism-button--small` | Small, with any variant and tone: 16px text (`buttonsmall`), padding 8px 12px (6px 12px inside `--secondary`'s 2px border), a 16px icon, and 16×16 with `--icon`. Without it, a button is regular |
| `prism-button--with-icon` | Spacing for a button with an icon (with `--primary`, `--secondary`, `--plain` or `--soft`) |
| `prism-button--success`, `--warning`, `--danger`, `--neutral`, `--highlight` | Tones, with a variant: the background of `--primary`, the text (and border) of `--secondary`, `--plain`, `--link` and `--text`, the light background of `--soft` (no light color for `--neutral` and `--highlight`, so no soft look) |
| `prism-button--loading` | Loading: hides the label, shows the spinner |

### Fields

| Class | Description |
| --- | --- |
| `prism-text-field` | Single-line text field |
| `prism-text-field--invalid` | A text field with an invalid value; it keeps its warning border while it has focus, also over a `focus:border-*` utility |
| `prism-text-field--inverse` | A text field on a dark background |
| `prism-text-field--with-prefix` | A text field with a prefix: a `<div>` with the text field's classes around the prefix and the input |
| `prism-text-field__prefix` | The prefix, before the text: a currency symbol, or a picker of the app's |
| `prism-text-field__input` | The input in a text field with a prefix; `disabled` on it disables the field |
| `prism-text-area` | Multi-line text field; its height is the app's (`rows`, or a height class) |
| `prism-text-area--invalid` | A text area with an invalid value; it keeps its warning border while it has focus |
| `prism-text-area--inverse` | A text area on a dark background |
| `prism-text-area--rich-text` | A text area with rich text: a `<div>` with `prism-text-area` around the app's rich-text editor, its toolbar and its editing surface, 16px on every side |
| `prism-text-area__editor` | The editing surface of the app's rich-text editor, in a `--rich-text` text area: no frame of its own; `disabled` on it disables the text area, at the weight of `:disabled` |
| `prism-field` | A label and an error message around a control |
| `prism-field__label` | Form label; primary while the field's control has focus |
| `prism-field--invalid` | A field with an invalid value: a warning label, also while its control has focus |
| `prism-field--inverse` | A field on a dark background: a tertiary label while its control has focus |
| `prism-field__error-message` | Error message |

```html
<!-- A text area with rich text: the app's editor, its toolbar inside the box -->
<div class="prism-text-area prism-text-area--rich-text">
  <input id="notes" type="hidden" name="notes" />
  <trix-editor input="notes" class="prism-text-area__editor"></trix-editor>
</div>
```

### Image pickers

| Class | Description |
| --- | --- |
| `prism-image-picker` | A preview and the app's button beside it, or below it where the row has no room |
| `prism-image-picker--round` | A round preview, for a profile photo (rectangular has no class) |
| `prism-image-picker__preview` | The preview; an `<img>` in it covers it |

```html
<div class="prism-image-picker prism-image-picker--round">
  <div class="prism-image-picker__preview"><img src="/photo.jpg" alt="" /></div>
  <label>
    <span class="prism-button prism-button--secondary"><span class="prism-button__label">Change</span></span>
    <input type="file" accept="image/*" class="sr-only" />
  </label>
</div>
```

The file input is the app's. Keep it focusable, visually hidden (`sr-only`), not `hidden`, so a keyboard reaches the picker through it; its focus style (on the label around it, with `focus-within:`) is the app's too.

### Radio Buttons

| Class | Description |
| --- | --- |
| `prism-radio-group` | Container for radios |
| `prism-radio` | One option: the row with the control and its label |
| `prism-radio--disabled` | A disabled option |
| `prism-radio__control` | The radio input |
| `prism-radio__label` | The option's label |

### Select

| Class | Description |
| --- | --- |
| `prism-select` | Container |
| `prism-select__field` | The field that opens the list; `disabled` on it disables it |
| `prism-select__field--invalid` | A field with an invalid value; it keeps its warning border while it has focus |
| `prism-select--inverse` | A select on a dark background |
| `prism-select__icon` | The field's icon |
| `prism-select__listbox` | The list of options |
| `prism-select__option` | One option |
| `prism-select__option--selected` | The selected option |

### Spinner

| Class | Description |
| --- | --- |
| `prism-spinner` | Spinner (24px), in the text color around it |
| `prism-spinner--16`, `--20`, `--32` | Spinner of 16, 20 or 32px; 24px has no class |
| `prism-spinner--accent` | Accent colored |
| `prism-spinner--inverse` | White, for colored backgrounds; with a progress value, its track is white at 20% |
| `prism-spinner--progress` | With a progress value: a light grey ring with an arc in the spinner's color, as long as the value |
| `prism-spinner__track`, `prism-spinner__indicator` | The progress ring's two circles |

The spinner is an empty element drawn with an image (inline in `components.css`) as a mask over its text color, so a text color utility colors it too. A loading button's spinner is 20px.

With a progress value, the spinner holds an SVG ring instead of the image, in a box of 100 (see the example above): the indicator's `pathLength` is 100, so its `stroke-dasharray` is the value and 100. The ring's line is thicker than the spinner's own (16 of 100), and the spinner keeps turning. Give it `role="progressbar"` with `aria-valuenow`, `aria-valuemin` and `aria-valuemax`, and a name: `aria-label` (or `aria-labelledby`), saying what is loading. At 0, leave the indicator out: its round ends would still draw a dot. The Phoenix and React components write all of this from one number (`progress`), clamped to 0..100.

### Checkbox

| Class | Description |
| --- | --- |
| `prism-checkbox` | Checkbox input |

### Tags

| Class | Description |
| --- | --- |
| `prism-tag` | Base tag container |
| `prism-tag__label` | The tag's label |
| `prism-tag--accent` | Accent tag |
| `prism-tag--neutral` | Grey tag |
| `prism-tag--success`, `--warning`, `--danger` | Green, orange and red tags |

### Message Bars

| Class | Description |
| --- | --- |
| `prism-message-bar` | Base message bar: its message centred, 40px high with one line, and 12px above and below more lines |
| `prism-message-bar--info`, `--success`, `--warning`, `--danger` | Tones |

### Step Indicators

| Class | Description |
| --- | --- |
| `prism-step-indicator` | The numbered circle of one step |
| `prism-step-indicator--incomplete` | A step not reached yet |
| `prism-step-indicator--current` | The current step |
| `prism-step-indicator--complete` | A completed step |

## Migrating from 0.1.7

0.2.0 renames every component class to the names design systems share; no old class is kept. Replace each 0.1.7 class with its 0.2.0 class.

**Two names are reused, so rename these first:** `prism-radio` (0.1.7's input) becomes `prism-radio__control` before `prism-radio-label` becomes `prism-radio`. And a `prism-spinner` on an `<img>` becomes an empty `<span class="prism-spinner">` before anything else. Replacing the table from top to bottom would otherwise turn the radio's row into a control as well.

| 0.1.7 class | 0.2.0 class |
| --- | --- |
| `prism-btn` | `prism-button` |
| `prism-btn-content` | `prism-button__label` |
| `prism-btn-primary` | `prism-button--primary` |
| `prism-btn-secondary` | `prism-button--secondary` |
| `prism-btn-plain` | `prism-button--plain` |
| `prism-btn-link` | `prism-button--link` |
| `prism-btn-label` | `prism-button--text` (see below) |
| `prism-btn-primary-icon` | `prism-button--primary prism-button--with-icon` |
| `prism-btn-secondary-icon` | `prism-button--secondary prism-button--with-icon` |
| `prism-btn-plain-icon` | `prism-button--plain prism-button--with-icon` |
| `prism-btn-success` | `prism-button--success` |
| `prism-btn-warning` | `prism-button--warning` |
| `prism-btn-danger`, `prism-btn-delete` | `prism-button--danger` |
| `prism-btn-loading` | `prism-button--loading` |
| `prism-input` | `prism-text-field` |
| `prism-input-error` | `prism-text-field--invalid` |
| `prism-input-dark` | `prism-text-field--inverse` |
| `prism-textarea` | `prism-text-area` |
| `prism-label` | `prism-field__label` |
| `prism-label-error` | `prism-field__error-message` |
| `prism-radio-group` | `prism-radio-group` |
| `prism-radio-label` | `prism-radio` |
| `prism-radio-label disabled` | `prism-radio prism-radio--disabled` |
| `prism-radio` | `prism-radio__control` |
| `prism-radio-text` | `prism-radio__label` |
| `prism-dropdown` | `prism-select` |
| `prism-dropdown-input` | `prism-select__field` |
| `prism-dropdown-icon` | `prism-select__icon` |
| `prism-dropdown-options` | `prism-select__listbox` |
| `prism-dropdown-option` | `prism-select__option` |
| `prism-dropdown-option selected` | `prism-select__option prism-select__option--selected` |
| `prism-spinner` | `prism-spinner` |
| `prism-spinner-sm` | `prism-spinner--16` |
| `prism-spinner-lg` | `prism-spinner--32` |
| `prism-spinner-primary` | `prism-spinner--accent` |
| `prism-spinner-white` | `prism-spinner--inverse` |
| `prism-checkbox` | `prism-checkbox` |
| `prism-tag` | `prism-tag` |
| `prism-tag-inner` | `prism-tag__label` |
| `prism-tag-primary` | `prism-tag--accent` |
| `prism-tag-secondary` | `prism-tag--neutral` |
| `prism-tag-success` | `prism-tag--success` |
| `prism-tag-warning` | `prism-tag--warning` |
| `prism-tag-error`, `prism-tag-danger` | `prism-tag--danger` |
| `prism-alert` | `prism-message-bar` |
| `prism-alert-info` | `prism-message-bar--info` |
| `prism-alert-success` | `prism-message-bar--success` |
| `prism-alert-warning` | `prism-message-bar--warning` |
| `prism-alert-error` | `prism-message-bar--danger` |
| `prism-number-icon` | `prism-step-indicator` |
| `prism-number-icon-inactive` | `prism-step-indicator--incomplete` |
| `prism-number-icon-active` | `prism-step-indicator--current` |
| `prism-number-icon-completed` | `prism-step-indicator--complete` |

Also:

- **Spinner.** It is no longer a tinted image: use an empty element (`<span class="prism-spinner"></span>`, not an `<img>`). Its image is inline in `components.css` and drawn as a mask over its text color, so CSS that drew it as a mask in an app can go, and the app serves no image for it. In a button it shows only while the button has `prism-button--loading`.
- **Spinner sizes by their pixels.** `--16`, `--20` and `--32` (24px has no class); there is no `--small` or `--large`. In Phoenix `size={16}`, in React `size={16}`. A loading button's spinner is 20px (it was 24px): the components render `prism-spinner prism-spinner--20` in it. **In markup you write yourself, add `prism-spinner--20` to a loading button's spinner** (`<span class="prism-spinner prism-spinner--20"></span>`): the button centers its spinner by half of 20px, so a plain `prism-spinner` (24px) sits 2px right of and below the center.
- **Spinner progress** is new: `--progress` with an SVG ring, or `progress={40}` in the Phoenix and React components, which add `role="progressbar"` and the ARIA values. Name it with `aria-label` (or `aria-labelledby`). The track is light grey (`#eeeeee`), and white at 20% on the inverse spinner, so its white arc reads on primary, `on-surface` and error. On tertiary, success and warning even the white arc alone is below 3:1 against the background.
- **Buttons with an icon** also take their variant's disabled look now.
- **Tones color by variant.** A tone colors a primary button's background, and the text and border of the other variants: `.prism-button--primary.prism-button--danger`, `.prism-button--secondary.prism-button--danger`. A tone class without a variant class no longer colors anything. `--neutral` (dark grey) and `--highlight` (yellow) are new tones, and `--soft` and `--icon` new variants.
- **Plain and text buttons fit their text** unless they have `prism-button--padded` (15px top and bottom, 16px at the sides, as tall as a primary button). Without it, a plain button is as in 0.1.7 (4px top and bottom, none at the sides); a text button keeps 0.1.7's label button's 1px top and bottom but has no padding at the sides (it had 16px). The Phoenix and React components add `--padded` by default (`padded={false}` leaves it off).
- **The icon's side.** The Phoenix and React components put the icon before the label by default now (at its start), and after it with `icon_position={:end}` / `iconPosition="end"`; they used to put it after the label. In plain HTML, the order of the elements is the side.
- **An invalid text field keeps its warning border while it has focus**, on the inverse field too: `prism-text-field--invalid` now outweighs `:focus`, where 0.1.7's focus border replaced it. CSS that an app wrote for this can go. These selectors also beat an app's own focus border on an invalid field, a `focus:border-*` utility or a rule such as `.prism-text-field--invalid:focus`; for another color there, use the important modifier (`focus-within:!border-…`) or `.prism-text-field.prism-text-field--invalid:focus-within` after Prism's CSS. Use `focus-within`, not `focus`: it holds on a plain `<input>` and on a text field with a prefix, whose focus is on the input inside it.
- **A text field's prefix** is new (`prism-text-field--with-prefix`, `__prefix`, `__input`). For it, the text field's focus and disabled rules are `.prism-text-field:focus-within` and `.prism-text-field:is(:disabled, :has(> :disabled))`, which hold on a plain `<input>` too, at the weight of `:focus` and `:disabled`. Adding or removing the prefix on a field that is on screen swaps its element (an `<input>` for a `<div>` around a new one), so the input loses its focus and an uncontrolled value: give a field that may get a prefix one from its first render.
- **A text area's height is the app's.** 0.1.7's `prism-textarea` had a minimum height of 256px; `prism-text-area` has none, so without `rows` or a height class it is the browser's default (two rows). Give it its height per use (`rows="8"`, `h-64`). It has the text field's states and variant too: `prism-text-area--invalid`, `disabled`, `prism-text-area--inverse`.
- **A rich-text area** is new: a `<div class="prism-text-area prism-text-area--rich-text">` around the app's rich-text editor puts its toolbar and its editing surface in one box, with the field's border, focus (`:focus-within`) and invalid looks and 16px on every side; combine it with `--inverse` on a dark background. Give the editing surface `prism-text-area__editor`, which takes away its own frame, and whose `disabled` disables the box. With Trix: `<trix-editor class="prism-text-area__editor">` in the `<div>`; Trix puts its toolbar beside it, inside the box. The toolbar's and the content's styles stay the editor's.
- **A select's field** takes `disabled` and `prism-select__field--invalid`, and the select `prism-select--inverse`, as the text field does.
- **A field's label follows its control.** Put the label and the control in a `prism-field`: its label is primary while the control has focus (tertiary with `prism-field--inverse`), and warning with `prism-field--invalid`, also while focused. Its own `color` beats a text-color utility on the label (two classes, or one and `:focus-within`); use the important modifier for another color.
- **An image picker** is new (`prism-image-picker`, `--round`, `__preview`); the button in it is the app's own `prism-button`.
- **Two classes beat one utility.** These rules are two classes together, which is more specific than one Tailwind utility, so a utility on such a button no longer wins as it did on 0.1.7's single classes; use Tailwind's important modifier (`!px-4`, `!text-on-surface`) or your own CSS for it:
  - a button with an icon (`.prism-button--primary.prism-button--with-icon`): its padding and gap, where 0.1.7's `prism-btn-primary-icon` was one class;
  - a tone (`.prism-button--secondary.prism-button--danger`): its text, border and background colors, where 0.1.7's `prism-btn-danger` was one class;
  - `--padded` with a variant (`.prism-button--text.prism-button--padded`): its padding, so a padding utility on a padded plain or text button doesn't win either;
  - a round image picker's preview (`.prism-image-picker--round .prism-image-picker__preview`): its height, so `h-[150px]` on it alone leaves a 120px-high oval; use `!h-[150px]`.
- `prism-max-lines-*` and `prism-text-shadow*` (in `css/base.css`) keep their names.

## License

MIT - See LICENSE file for details.

Fonts are licensed under the SIL Open Font License (OFL).
