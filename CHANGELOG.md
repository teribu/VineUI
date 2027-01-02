# Changelog

## v0.3.0

- Added Lucide icons with `VineUI.getIcon(name, size, properties)` and optional tab icons. Updated the search magnifier, dropdown arrows, notification close button, and theme switch.
- Sized tabs to their content, aligned the selection indicator with the active tab, and updated page transitions with scaling and blur.
- Added Vindex to Ctrl + Space with ghost text, value suggestions, matching commands above flags and recency ranking within each group, and the `set`, `get`, `reset`, `delete`, `hide`, `maximize` and `close` commands.
- Vindex ignores leading whitespace in commands and searches.
- Flag names now reject `:` at registration to reserve it for future property syntax.
- The search shortcut restores a hidden window and opens Vindex together. Selecting a control centers it within the scroll limits before flashing its outline.
- Enter, Tab and Right at the end of the input complete a highlighted command that needs a flag. Tab only fills text for actions. Enter runs actions and uses the selected flag for get, reset and delete. Set opens value suggestions.
- Added selectable value rows and hints for ranges, text, hex colors and keys. Search suggestions now require a control in a tab. Full flag names still work for get, set and reset.
- Vindex marks current values as `selected` and defaults as `default`, with `default` taking precedence. The unfiltered value list keeps its original order and highlights the first current value. Typing a prefix highlights the first match.
- Added the **Skip delete confirmation** toggle to the example settings and removed the size-reset demo button. The toggle shares the saved `dont_ask_again.delete` preference.
- Made the 30-pixel dialog preference row transparent. Toggling fades and scales the checkmark. The dark dialog stroke now matches search.
- Added hover and press feedback to Yes and No with separate transparency settings for keyboard focus. Removed checkbox hover and the `dialog.checkboxHover` and `dialog.checkboxHoverTransparency` theme keys.
- Added `window:close()` for animated dismissal with an optional closing notification. Existing notifications keep their last theme and scale until dismissed. `window:destroy()` immediately removes the window and notifications.
- Breaking change for code that inspects the GUI tree. Notifications now live in a sibling `VineUINotifications` ScreenGui and remain visible when the window is hidden. Removed the separate `VineUIRestoreHint` stack. The restore reminder now joins the regular stack.
- Vindex uses the window notifications for `hide` and `close` to avoid duplicates.
- Added theme transparency keys for control descriptions, slider tracks and off switches. Descriptions use `color.text` with `text.descriptionTransparency`.
- The slider track and off switch blend with the background using `slider.track` (black in light, white in dark) and its `switch.off` alias. Both themes default to `slider.trackTransparency` of `0.88` and `toggle.offTransparency` of `0.85`. Slider hover and drag reduce track transparency by `0.08` and `0.16` from idle.
- Up and Down move only the highlight. Right at the end of the input completes the highlighted row or ghost text like Tab. Both keys fill action verbs without running them.
- An empty query shows only recent and suggested controls with the default placeholder. Tab and Right leave it empty. Commands appear when a typed prefix matches their names.
- Recent control selections are limited to 10. Flag suggestions track recent use separately for each verb.
- Vindex strips line breaks and tabs before parsing and clips long input and ghost text inside the search bar.
- Added `window:dialog` with Yes focused by default, keyboard navigation, a shared search backdrop and an optional **Don't ask again** checkbox for `delete`. Deletion lasts for the session and can invalidate references held by other code.
- Restored the search surface and translucent accent buttons for dialogs. Yes is on the left and No is on the right. The Vindex `close` command always asks “Are you sure you want to close this window?” without a checkbox.
- Added dialog theme keys, content-based sizing with scrolling for long text, and an animated Lucide checkmark for the preference row.
- Added command row theme keys and updated Luau Bundler to v1.3.0.
- Migrated modules to string requires and updated the bundler to resolve `@self/`, `./`, and `../` paths.
- Refactored search visibility animations with `visibilityFade` and synchronized backdrop blur with the fade.
- Changed `search.backdropTransparency` from 0.8 to 0.75 in the dark theme.
- Fixed Enter and KeypadEnter confirming a dialog on the same press that opened it.
- Breaking: theme key search.opaqueTransparency removed. Remove it from custom themes and use `search.transparency` for the blurred panel. The opaque fallback uses zero transparency.

## v0.2.0

- Fixed wrapped notification text and matched notification scaling to the window. Centered multi-select labels and matched the color picker height to standard inputs.
- Animated multi-select dots and the color picker panel. Moved the hex input beside a square color swatch.
- Adjusted notification sizing, displayed progress as a percentage, and corrected the middle dot in search and example text.
- Added keybinds, HSV and hex color pickers, dividers, and paragraphs.
- Added `multi = true` for dropdowns and `input = false` for read-only progress sliders.
- Extended the standalone save manager to persist control values, window preferences, and recent searches with legacy JSON support.
- Added the new controls to both examples and enabled file persistence in the standalone example.

- Added `VineUI:createKeySystem()` with a separate key entry screen. A successful check runs the callback that creates the window.
- Added timed key entry feedback for copied links, invalid keys, and successful checks. Updated the example splash to show interface setup steps.
- Updated resize handles to use the theme accent color with distinct hover and drag states.
- Added fading scrollbars to tabs and search results. They appear on mouse movement or scrolling and fade after one second of inactivity.
- Added an inset shadow to the light window surface.
- Replaced the simulated blur with native Roblox `UIBlur` and removed the demo image overlays.
- Added heavy blur to the window and notifications. Both fade the blur tint as they open and close.
- Updated the window and notification backgrounds to use 0.2 transparency. Notifications now use a custom image only when `notificationImage` is supplied.
- Restyled the command search panel, shadow, query bar, and selected results. The panel uses medium blur and the backdrop fades a light blur with the overlay.
- Added opaque fallback backgrounds for the window, notifications, and search panel on clients without blur support.
- Rebuilt the startup splash with a themed overlay, heavy blur, and an inset shadow. The light theme uses RGB(248, 249, 255).
- Added `splashScreen.title` for rich text and `splashScreen.loadSteps` for ordered startup callbacks. Existing top-level `loadSteps` remains supported.
- Exposed `VineUI.version` and updated both examples to show the v0.2.0 splash.
- Regrouped the light and dark themes into flat `group.name` keys such as `surface.splash`, `color.accent` and `search.highlight`, the same style as Zed themes and VS Code `colorCustomizations`. The groups are `color`, `surface`, `notification`, `input`, `card`, `field`, `tab`, `button`, `resize`, `chart`, `switch`, `status`, `search` and `snap`.
- Theme values can alias another key with a string, for example `["search.highlight"] = "color.accent"`. A string that is not an existing key is kept as is.
- Breaking: the old flat theme names (`accent`, `cardTransparency`, `searchHighlight` and so on) are replaced by the new keys. This affects `window:setTheme()` tables, `window:getTheme()`, `VineUI.themes`, the `tone` option of `addSection`, and the save manager, which skips custom themes saved with the old names.
- Added `VineUI:onSearchHistoryChanged(callback)`, and made `window:setTheme()` use the updated theme when a named theme is applied again.
- Added `addons/addblank.py`, a dev script that only inserts blank lines between logical blocks in `.luau` files, and applied it to `src` and `addons`.
- Removed the `VineUISaveManager` mapping from `default.project.json`. The save manager is loaded as a standalone file.

## 0.1.0

- Added draggable, resizable windows with responsive scaling, edge and corner snapping, and light and dark themes.
- Added searchable tabs, flagged controls, sections, responsive columns, metrics, bar charts, and data tables.
- Added a startup splash with ordered callbacks, a status bar, and stacked notifications. The splash and notification backgrounds support custom images or solid colors.
- Included a Rojo example, a single-file bundle, and an optional save manager with a storage adapter.
