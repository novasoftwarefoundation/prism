# 0017: Native-only components: the navigation bar and tabs

Status: proposed, 2026-12-02

(0016 is left to the dark-mode work, which named it first.)

## Context

The native apps' redesign has a bottom navigation (Home, Deelnemen, Ontdekken, Account) and a row of tabs at the top of a page (the account page's Profile, Payouts, Panl). Both have a design for iOS and for Android, and none yet for the web. The design is the iOS and Android tabs and navigation bars in Figma's [Design system](https://www.figma.com/design/RXKuvMFGz3Eln5MNPJ1q6a/Design-system?node-id=1-444) file; "read from the design" in `design/lib/components.ex` means read from there.

ADR 0001 makes every target know every component of the design (decision 3.2): a component the web target doesn't know fails its generation. So a component with only a native design would need web mechanics, React and Phoenix components and an overview sheet that no design backs, or it stays out of Prism, and each app copies its values by hand: the drift ADR 0001 rejects.

On iOS the bottom navigation stays the system's tab bar (SwiftUI's `TabView`), whose background, capsule behind the selected item and label type are the system's; it takes a tint for the selected item. On Android it is Material's `NavigationBar`, which takes colors for its container, its items and its indicator. Tabs differ more: on iOS the selected tab is a pill in a track, on Android a line under it in Material's tab row.

## Decision

1. **`native: true` on a component** makes it native only. The Swift and Kotlin targets write it as any other component; the web, React, Phoenix and design-tool targets leave it out (`Prism.Generator.Web.without_native/1`, at each of their entry points). The schema data has `native` on every component, `false` unless the design says `true`.

2. **The schema refuses what makes no sense, at compile time on the line:**
   - `native:` other than `true` or `false`;
   - a `web:` binding on the component or any of its nodes, since no web target writes it;
   - a part that is a native-only component in a component the web writes (only another native-only component may have one).

   The web's own checks of a part that is another component (`check_part/3` and its kin) don't apply to a native-only component.

3. **`navigation_bar`**, native only: a container (`white`), an `item` (`grey1`, `captionsmall` type, `primary` while `selected`) and an `indicator` (`primarylight`, full radius).
   - Swift: `.prismNavigationBar()`, a `ViewModifier` on the system's `TabView` that gives it the selected item's color as its tint. The bar's background, its capsule and its labels' type and unselected color stay the system's; `PrismNavigationBarLooks` has them as data.
   - Kotlin: `PrismNavigationBar { PrismNavigationBarItem(selected, onClick, icon, label = …) }` on Material's `NavigationBar` and `NavigationBarItem`: the container color, the items' colors selected or not, the indicator's color, and the item's type on the label.

4. **`tabs`**, native only, with per-platform bindings (ADR 0001, decision 3): a `grey5` container (on iOS a full radius and 2 inside), a `tab` (`grey2`, the tags' subhead on 14/16; selected `white` on iOS and `primary` on Android; on iOS 6 by 12 inside), an `indicator` (`primary`; a full-radius pill on iOS, 2 high on Android) and a `divider` (Android only: 1 high, `grey3`).
   - Swift: `PrismTabs(selection: $page) { Text("Profile").tag(Page.profile) … }`, a row of buttons over the tagged views, as a `Picker` takes them, the indicator behind the selected one sliding to the next pick; a tab bar for VoiceOver with the selected tab selected, its text growing with Dynamic Type.
   - Kotlin: `PrismTabRow(selectedTabIndex) { PrismTab(selected, onClick) { Text("Profile") } }` on Material's `PrimaryTabRow` and `Tab`: the container color, the indicator across the selected tab's width and the divider drawn as their looks, the tab's colors and type. Material keeps the tabs' height and padding.

5. **The web follows once a web design exists**: removing `native: true` then makes every web target need the component's mechanics, as any new kind does.

## Alternatives

| Option | Why not |
|---|---|
| Web mechanics, React and Phoenix components now | No web design backs them; they would be guesses that the web design then changes. |
| The two components in the apps, by hand | The drift ADR 0001 rejects: the apps copy Prism's colors and type. |
| `targets: [:ios, :android]` on a component | More than the one case there is; a component for one native platform only has no design to back it either. Add it when there is one. |
| A custom tab bar on iOS, drawn as the design's capsule | The system's tab bar (Liquid Glass on iOS 26) is what iOS users know, with its accessibility and its minimized and sidebar forms; it can't draw a custom capsule. |
| Material's `SecondaryTabRow` on Android | Its indicator is the same line, but the design's tabs are a page's primary destinations, which `PrimaryTabRow` is for. |

## Consequences

- The Swift package has `NavigationBar.swift` and `Tabs.swift`, the Kotlin library `NavigationBar.kt` and `Tabs.kt`; the web, React, Phoenix and design-tool files don't change.
- The design shows values read from the design (12/16 labels, about 15 on iOS tabs) mapped to the closest typography Prism has: `captionsmall` (12/14) and the subhead font on 14/16.
- On Android the tab's and the item's labels fade between their colors over the design's 150 ms (`@motion`), as the web's transitions do, rather than switch at once.
- On iOS the navigation bar's tint reaches the tabs' content too, as SwiftUI's tint does; the unselected items keep the system's label color.
- The design swaps outline icons for filled ones on the selected item: that is the app's choice of icons, not Prism's.
