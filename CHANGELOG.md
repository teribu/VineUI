# Changelog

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
