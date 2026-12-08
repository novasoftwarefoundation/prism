defmodule Prism.Design.Components do
  @moduledoc """
  Prism's components, taken from prism 0.1.7 (`css/components.css`), on
  Prism's tokens (`Prism.Design.Tokens`). This module is Prism's whole design:
  the tokens and the components.

  Only the look is here: colors, sizes, spacing, type, borders, radii,
  shadows, opacity and motion, and how states change them. What a component
  does, and how a platform builds it, is not: each target adds its mechanics
  (`Prism.Generator.Web.Components` for the CSS). ADR 0002 records which values
  are tokens, and the names.

  The names are the ones design systems share (ADR 0002): a component, its
  parts, and separate axes for `variant` (prominence), `tone` (color meaning),
  `size` and `status`; a spinner's sizes are named by their px (ADR 0007).
  Tones are `accent`, `neutral`, `highlight`, `info`,
  `success`, `warning` and `danger`. The web target's mechanics are keyed on the
  component and part names too, so a rename changes the generator as well.

  The `web:` bindings hold only the comments of `css/components.css`.
  """
  use Prism.Generator.Schema, tokens: Prism.Design.Tokens

  web components_doc: """
      Prism UI - Component Classes

      Pre-built component classes for common UI elements.
      These classes encapsulate the Tailwind utilities for easy reuse.
      """

  @motion {150, :ease_in_out}

  # The look of a text field: the text field, the text area and the select's field.
  @field [
    typography: :body,
    foreground: :grey1,
    background: :white,
    border: [width: 2, color: :grey3],
    radius: :default
  ]

  component :button, web: [section: "Buttons", doc: "Base button styles"] do
    style typography: :button, radius: :default, transition: @motion
    part :label
    # The app puts the icon at the start (the default) or the end of the label.
    part :icon, position: :start
    # 20px, beside the 18px label.
    part :spinner, component: :spinner, variants: [size: 20]

    # With an icon, a button spaces the icon from its label (`--with-icon`).
    variant :primary,
      background: :primary,
      foreground: :white,
      padding: [y: 15, x: 16],
      web: [doc: "Primary button - filled background"] do
      state :pressed, padding: [top: 16, bottom: 14], shadow: :prism_btn_pressed
      state :disabled, opacity: 0.5

      with_part :icon, padding: [y: 4, x: 16], gap: 12, web: [doc: "Primary button with icon"] do
        state :pressed, padding: [top: 5, bottom: 3]
      end
    end

    variant :secondary,
      background: :transparent,
      foreground: :primary,
      border: [width: 2, color: :primary],
      padding: [y: 13, x: 16],
      web: [doc: "Secondary button - outlined"] do
      # The deprecated top2px: it has no replacement yet.
      state :pressed, padding: [top: 14, bottom: 12], shadow: :top2px
      state :disabled, opacity: 0.5
      with_part :icon, gap: 12, web: [doc: "Secondary button with icon"]
    end

    # Without padding (`padded` off), a plain or text button fits its text.
    variant :plain,
      background: :transparent,
      foreground: :grey1,
      padding: [y: 4, x: 0],
      web: [doc: "Plain button - text only, no background"] do
      state :pressed, padding: [top: 5, bottom: 3]
      with_part :icon, gap: 8, web: [doc: "Plain button with icon"]
    end

    variant :link,
      background: :transparent,
      foreground: :primary,
      decoration: :underline,
      padding: [y: 0, x: 0],
      emphasis: :supporting,
      web: [doc: "Link button - looks like a text link"] do
      state :hovered, decoration: :none
    end

    # Was 0.1.7's label button.
    variant :text,
      foreground: :primary,
      padding: [y: 1, x: 0],
      web: [doc: "Text button - brand-colored text, minimal styling"] do
      state :pressed, padding: [top: 2, bottom: 0]
      with_part :icon, gap: 8, web: [doc: "Text button with icon"]
    end

    # The tone's light color behind the tone's color, as a primary button is laid out.
    variant :soft,
      background: :primarylight,
      foreground: :primary,
      padding: [y: 15, x: 16],
      web: [doc: "Soft button - the tone's light color as its background"] do
      state :pressed, padding: [top: 16, bottom: 14], shadow: :prism_btn_pressed
      state :disabled, opacity: 0.5

      with_part :icon, padding: [y: 4, x: 16], gap: 12, web: [doc: "Soft button with icon"] do
        state :pressed, padding: [top: 5, bottom: 3]
      end
    end

    # An icon only: the app gives the icon and a label for assistive technology. No
    # padding and no background, also without an app's CSS reset.
    variant :icon,
      size: 24,
      padding: [y: 0, x: 0],
      background: :transparent,
      web: [doc: "Icon button - an icon only"] do
      state :pressed, opacity: 0.8
    end

    # While loading, the label is hidden and the spinner shows in its place.
    state :loading, web: [doc: "Button with loading state"] do
      part :label, opacity: 0
    end

    # Combined with a variant above: `prism-button--primary prism-button--danger`.
    # Without a tone, a button is accent, which has no class. A tone colors the
    # background of a primary button, and the text (and the border) of the
    # others; a soft button takes the tone's light color as its background. The
    # neutral and highlight tones have no light color, so no soft look.
    variants :tone, default: :accent, web: [doc: "Tones"] do
      variant :success do
        with_variant(:primary, background: :success, foreground: :white)
        with_variant(:secondary, foreground: :success, border: [color: :success])
        with_variant([:plain, :link, :text], foreground: :success)
        with_variant(:soft, background: :successlight, foreground: :success)
      end

      variant :warning do
        with_variant(:primary, background: :warning, foreground: :white)
        with_variant(:secondary, foreground: :warning, border: [color: :warning])
        with_variant([:plain, :link, :text], foreground: :warning)
        with_variant(:soft, background: :warninglight, foreground: :warning)
      end

      variant :danger do
        with_variant(:primary, background: :error, foreground: :white)
        with_variant(:secondary, foreground: :error, border: [color: :error])
        with_variant([:plain, :link, :text], foreground: :error)
        with_variant(:soft, background: :errorlight, foreground: :error)
      end

      variant :neutral do
        with_variant(:primary, background: :grey1, foreground: :white)
        with_variant(:secondary, foreground: :grey1, border: [color: :grey1])
        with_variant([:plain, :link, :text], foreground: :grey1)
      end

      variant :highlight do
        with_variant(:primary, background: :tertiary, foreground: :grey1)
        with_variant(:secondary, foreground: :tertiary, border: [color: :tertiary])
        with_variant([:plain, :link, :text], foreground: :tertiary)
      end
    end

    # Without a size, a button is regular, which has no class: the looks above.
    # A small button has every variant and tone, with the buttonsmall typography,
    # less padding (the secondary's border taken off it, as above) and a 16px icon.
    variants :size, default: :regular, web: [doc: "Sizes"] do
      variant :small, typography: :buttonsmall, web: [doc: "Small button"] do
        part :icon, size: 16

        with_variant [:primary, :soft], padding: [y: 8, x: 12] do
          state :pressed, padding: [top: 9, bottom: 7]
        end

        with_variant :secondary, padding: [y: 6, x: 12] do
          state :pressed, padding: [top: 7, bottom: 5]
        end

        with_variant(:icon, size: 16)

        # The web's buttonsmall rule comes after the link's emphasis and would take its
        # weight; the native targets keep the emphasis apart from the typography.
        with_variant(:link, emphasis: :supporting)
      end
    end

    # On by default: a plain or text button as tall as a primary or secondary one
    # beside it, of its size.
    flag :padded, default: true, web: [doc: "Plain and text buttons with padding"] do
      with_variant [:plain, :text], padding: [y: 15, x: 16] do
        state :pressed, padding: [top: 16, bottom: 14]

        with_variant :small, padding: [y: 8, x: 12] do
          state :pressed, padding: [top: 9, bottom: 7]
        end
      end
    end
  end

  component :text_field, web: [section: "Text fields", doc: "Base text field styles"] do
    input_property(:debounce_ms,
      type: :integer,
      unit: :millisecond,
      min: 1,
      max: 2_147_483_647,
      default: nil
    )

    style [height: 44, padding: [x: 12]] ++ @field ++ [transition: @motion, placeholder: :grey2]

    # Before the text: a currency symbol, or the app's own picker. It fills the field's
    # height, with a line at its end.
    part :prefix,
      background: :grey6,
      padding: [x: 12],
      border: [width: 1, color: :grey3, sides: [:right]],
      web: [doc: "Text field with a prefix"]

    state :focused, border: [color: :primary]
    state :disabled, foreground: :grey3, background: :grey5
    state :invalid, border: [color: :warning], web: [doc: "Text field with an invalid value"]

    # On a dark background.
    variant :inverse, web: [doc: "Text field on a dark background"] do
      state :focused, border: [color: :tertiary]
    end
  end

  # Its height is the app's, which sets it per use.
  component :text_area, web: [doc: "Text area"] do
    input_property(:debounce_ms,
      type: :integer,
      unit: :millisecond,
      min: 1,
      max: 2_147_483_647,
      default: nil
    )

    style [padding: [y: 8, x: 12]] ++ @field ++ [transition: @motion, placeholder: :grey2]
    state :focused, border: [color: :primary]
    state :disabled, foreground: :grey3, background: :grey5
    state :invalid, border: [color: :warning], web: [doc: "Text area with an invalid value"]

    # On a dark background.
    variant :inverse, web: [doc: "Text area on a dark background"] do
      state :focused, border: [color: :tertiary]
    end

    # The editor in it: the plain text area (no class), or the app's rich-text editor,
    # whose toolbar and content styles are the editor's own. Combines with inverse.
    variants :editor, default: :plain do
      variant :rich_text, padding: [y: 16, x: 16], web: [doc: "Text area with rich text"]
    end
  end

  # A label and an error message around a control. Its label takes the control's focus
  # color while the control has focus, and the warning color while the field is
  # invalid, which wins over the focus (ADR 0008).
  component :field, web: [section: "Fields"] do
    part :label, typography: :title6, foreground: :grey1, margin: [bottom: 8]
    part :error_message, typography: :caption, foreground: :warning, margin: [top: 4]

    state :focused, web: [doc: "Field whose control has focus"] do
      part :label, foreground: :primary
    end

    state :invalid, web: [doc: "Field with an invalid value"] do
      part :label, foreground: :warning
    end

    # On a dark background.
    variant :inverse, web: [doc: "Field on a dark background"] do
      state :focused do
        part :label, foreground: :tertiary
      end
    end
  end

  component :radio_group, web: [section: "Radio Buttons"] do
    style gap: 32, margin: [left: 6]
  end

  # One option: the row with the control and its label.
  component :radio do
    style gap: 18
    state :disabled, opacity: 0.5

    part :control,
      size: 12,
      radius: :full,
      outline: [width: 2, color: :grey3, offset: 4],
      transition: @motion do
      state :checked, background: :primary, outline: [color: :primary]
    end

    part :label, typography: :label, foreground: :grey1, margin: [top: 2]
  end

  component :select, web: [section: "Select"] do
    part :field, [height: 44, padding: [left: 12, right: 40]] ++ @field do
      state :focused, border: [color: :primary]
      state :disabled, foreground: :grey3, background: :grey5
      state :invalid, border: [color: :warning]
    end

    part :icon, inset: [right: 12]

    # The list opens 4px below the 44px field.
    part :listbox,
      inset: [left: 0, top: 48],
      background: :white,
      radius: :default,
      shadow: :prism_card,
      max_height: :dropdown,
      padding: [y: 16, x: 0]

    part :option,
      height: 40,
      padding: [y: 0, x: 32],
      typography: :button,
      foreground: :grey1,
      transition: {100, :ease_in_out} do
      state :hovered, background: :grey5
      state :selected, foreground: :primary
    end

    # On a dark background.
    variant :inverse, web: [doc: "Select on a dark background"] do
      part :field do
        state :focused, border: [color: :tertiary]
      end
    end
  end

  # Drawn in its text color; without a variant, it takes the text color around it.
  component :spinner, web: [section: "Spinner"] do
    style size: 24, rotation: {1000, :linear}

    # Named by their px; 24 is the spinner's own and has no class.
    variants :size, default: 24 do
      variant 16, size: 16
      variant 20, size: 20
      variant 32, size: 32
    end

    variant :accent, foreground: :primary, web: [doc: "Spinner colors"]
    # On a colored or dark background. With a progress value, its white arc goes on a
    # white track at 20%, which reads on primary, grey1, error and black. On
    # secondary, success and warning even the white arc alone is below 3:1.
    variant :inverse, foreground: :white do
      value(:progress, track: {:white, 0.2})
    end

    # With a progress value: a light grey track, and an arc in the spinner's color as
    # long as the value, with a thicker line than the spinner's own. grey4 is the
    # closest grey to the #e0e0e0 track this replaces.
    value(:progress,
      stroke: {16, :percent},
      track: :grey4,
      web: [doc: "Spinner with a progress value"]
    )
  end

  component :checkbox, web: [section: "Checkbox (bonus component)"] do
    style size: 20, border: [width: 2, color: :grey3], radius: 4, transition: @motion
    # The foreground is the check mark.
    state :checked, background: :primary, border: [color: :primary], foreground: :white
    state :disabled, opacity: 0.5
  end

  # Tags and message bars pair the subhead font (600) with the 14/16 text size, a
  # pair no typography token has; see ADR 0002.
  component :tag,
    web: [
      section: "Tags",
      doc: "Base tag styles - colored label with background opacity"
    ] do
    style radius: :default, background: :white

    part :label,
      radius: :default,
      padding: [y: 6, x: 12],
      typography: [font: :subhead, text: :tablehead]

    variants :tone, default: :accent do
      variant :accent, web: [doc: "Accent tag (default)"] do
        part :label, background: {:primary, 0.2}, foreground: :primary
      end

      variant :success, web: [doc: "Success tag"] do
        part :label, background: {:success, 0.2}, foreground: :success
      end

      variant :warning, web: [doc: "Warning tag"] do
        part :label, background: {:warning, 0.2}, foreground: :warning
      end

      variant :danger, web: [doc: "Danger tag"] do
        part :label, background: {:error, 0.2}, foreground: :error
      end

      # #666666 is no token.
      variant :neutral, web: [doc: "Neutral tag"] do
        part :label, background: {:grey2, 0.2}, foreground: "#666666"
      end
    end
  end

  # 40 high with one line; with more lines it grows and keeps 12 above and below them,
  # as on iOS, where Dynamic Type grows it (Flux 10549420830).
  component :message_bar, web: [section: "Message bars", doc: "Base message bar styles"] do
    style min_height: 40,
          padding: [y: 12, x: 16],
          radius: :default,
          typography: [font: :subhead, text: :tablehead]

    variants :tone, default: :info do
      variant :info,
        background: {:primary, 0.15},
        foreground: :primary,
        web: [doc: "Info message bar (default)"]

      variant :success,
        background: {:success, 0.15},
        foreground: :success,
        web: [doc: "Success message bar"]

      variant :warning,
        background: {:warning, 0.15},
        foreground: :warning,
        web: [doc: "Warning message bar"]

      variant :danger,
        background: {:error, 0.15},
        foreground: :error,
        web: [doc: "Danger message bar"]
    end
  end

  # The numbered circle of one step. 12/12 is no text size. The padding keeps room around
  # the number where the circle grows with it, at Android's 200% (Flux 10549420830); at
  # the default size the number fits in the 24 within it.
  component :step_indicator,
    web: [
      section: "Step indicators",
      doc: "Base step indicator - circular badge with number"
    ] do
    style size: 24,
          padding: [y: 4, x: 4],
          radius: :full,
          typography: [font: :label, text: {12, 12}]

    variants :status, default: :incomplete do
      variant :incomplete,
        background: :grey4,
        foreground: :grey2,
        web: [doc: "Incomplete step (default)"]

      variant :current, background: :primary, foreground: :white, web: [doc: "Current step"]

      variant :complete,
        background: :success,
        foreground: :white,
        web: [doc: "Complete step"]
    end
  end

  # A preview of the picked image, or of the app's placeholder, and the app's own
  # button to choose one: primary while there is no image, secondary with one. The
  # image covers the preview; the file input is the app's.
  component :image_picker, web: [section: "Image pickers"] do
    style gap: 24
    part :preview, width: 120, height: 90, background: :grey4, border: [width: 2, color: :grey4]
    part :button, component: :button

    # A profile photo is round; any other image is rectangular, which has no class.
    variants :shape, default: :rectangular do
      variant :round, web: [doc: "Round image picker, for a profile photo"] do
        part :preview, height: 120, radius: :full
      end
    end
  end

  # The app's bottom navigation, native only: the apps' design has it, the web has none
  # yet (ADR 0017). On iOS it is the system's tab bar, which takes only the selected
  # item's color, as its tint: its background, the capsule behind the selected item and
  # its labels' type stay the system's. On Android it is Material's navigation bar. "Read
  # from the design" here and in the tabs means Figma's Design system file:
  # https://www.figma.com/design/RXKuvMFGz3Eln5MNPJ1q6a/Design-system?node-id=1-444
  component :navigation_bar, native: true do
    # Read from the design: a white bar on Android.
    style background: :white

    # An item's icon and label. Read from the design: labels of 12/16, for which
    # captionsmall (12/14) is the closest typography; on iOS the system keeps its own
    # label type and its unselected color, which grey1 is close to.
    part :item, foreground: :grey1, typography: :captionsmall, transition: @motion do
      state :selected, foreground: :primary
    end

    # Read from the design: the pill behind the selected item's icon on Android.
    part :indicator, background: :primarylight, radius: :full
  end

  # A row of tabs at the top of a page (the account page's Profile, Payouts, …), native
  # only (ADR 0017). Read from the design: on iOS the selected tab is a pill in a track
  # with 2 around it; on Android a line under it, above a divider, in Material's tab row,
  # whose tabs keep Material's height and padding.
  component :tabs, native: true, ios: [radius: :full, padding: [y: 2, x: 2]] do
    style background: :grey5

    # Read from the design: labels of about 15 on iOS and 14 on Android; the tags'
    # pair of the subhead font and 14/16 is the closest. The tab's height on iOS is 28.
    part :tab,
      foreground: :grey2,
      typography: [font: :subhead, text: :tablehead],
      transition: @motion,
      ios: [padding: [y: 6, x: 12]] do
      state :selected, foreground: :white, android: [foreground: :primary]
    end

    part :indicator, background: :primary, ios: [radius: :full], android: [height: 2]
    part :divider, android: [background: :grey3, height: 1]
  end
end
