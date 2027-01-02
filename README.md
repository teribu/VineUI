<div align="center">

# VineUI Library

**A themed, searchable, snap-aware UI library for Roblox.**
Draggable and resizable windows, light and dark themes, flagged controls with built-in search, and dashboard elements, in plain Luau.

Made by [**@teribu**](https://github.com/teribu/)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-v0.3.0-6c63ff)
![Luau](https://img.shields.io/badge/language-Luau-00a2ff)
![Rojo](https://img.shields.io/badge/Rojo-7.8.1-e23636)

[Preview](#preview) · [Features](#features) · [Quick start](#quick-start) · [API](#window-api) · [Changelog](CHANGELOG.md) · [Author](https://github.com/teribu/)

</div>

---

## Preview

[![VineUI showcase](assets/preview.png)](https://youtu.be/5CR0Zz-Jgn8)

[![VineUI showcase, dark theme](assets/preview_dark.png)](https://youtu.be/5CR0Zz-Jgn8)

*Click the image to watch the showcase video.*

## Features

- **Windows that behave like windows.** Drag, resize from any edge or corner, double-click the drag bar to maximize, and drag to an edge to snap, with a live preview of the target region.
- **Responsive scaling.** The window scales uniformly to 60% of the viewport by default and shrinks to fit the shorter axis.
- **Light and dark themes**, switchable at runtime with `window:setTheme()`. Themes are flat `group.name` tables, and every surface, card, field and button transparency is adjustable.
- **Vindex.** Press **Ctrl + Space** to find flagged controls, jump to a result, or read and change values with commands.
- **Controls:** toggles, sliders (drag or type a value, or read-only progress), single and multi-select dropdowns, input boxes, buttons, keybinds, HSV and hex color pickers, labels, paragraphs, dividers, plus nested sections.
- **Dashboard elements:** responsive columns, metrics, bar charts and data tables.
- **Key system.** `VineUI:createKeySystem()` shows a separate key entry screen and runs a callback once the key passes.
- **Notifications, splash screen and status bar.** Stacked notifications, an ordered startup loader, and a status bar with running, idle and error states.
- **Safe by default.** Errors in control callbacks are caught and reported in Output, and `VineUI.errors` keeps the latest 50. Destroying a window disconnects everything it created.
- **Optional save manager** that persists flagged controls and window preferences using local files or a storage adapter.
- **Two ways to use it:** map the source with Rojo, or load a single bundled file with `loadstring`.

## Quick start

### Option A: loadstring

In a Roblox client environment that supports `loadstring` and `game:HttpGet`, load the bundle directly without Rojo. The generated file is about 417 KB including the Lucide icon tables. See [tests/test.luau](tests/test.luau) for the full example.

```luau
local VineUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/main.luau"))()

local window = VineUI:createWindow({
    title = "VineUI Library",
    status = "Ready",
})
```

### Option B: Rojo

Map the `src` directory to a `VineUI` ModuleScript in `ReplicatedStorage`, then use `require("@game/ReplicatedStorage/VineUI")` in a LocalScript. The full steps are under [Install in your experience](#install-in-your-experience).

### A small window

```luau
local window = VineUI:createWindow({
    title = "My hub",
    status = "Ready",
    theme = "dark",
    minimizeKey = Enum.KeyCode.RightControl,
})

local settings = window:addTab({ id = "settings", title = "settings", icon = "settings" })
local audio = settings:addSection({ title = "audio" })

audio:addToggle("audio.mute", {
    title = "Mute",
    description = "Silence all sound effects.",
    value = false,
    onChange = function(muted)
        window:setStatus(muted and "Muted" or "Unmuted", "idle")
    end,
})

audio:addSlider("audio.volume", {
    title = "Volume",
    min = 0,
    max = 100,
    step = 5,
    value = 60,
    onChange = function(value)
        print("Volume", value)
    end,
})

audio:addButton({
    title = "Test notification",
    text = "Send",
    onClick = function()
        window:notify({ title = "Hello", text = "VineUI is running.", duration = 3 })
    end,
})

settings:show()
```

Press **Ctrl + Space** and type `volume`: the search finds the slider and jumps to it.

## Requirements

Run VineUI on the Roblox client with a `PlayerGui`. Verify support for `UIShadow`, `UIFlexItem`, `GuiObject.Interactable` (on UI instances), and `ScreenGui.ScreenInsets` in your target Studio and client versions.

The default splash image and any custom notification images require access to their Roblox assets. Verify that each asset is public or that your experience has permission to use it.

## Run the example

Run `rojo build default.project.json -o Example.rbxl` from the repository root. Open `Example.rbxl` in Roblox Studio, then run `rojo serve default.project.json` and connect with the Rojo plugin. Press **Play (F5)**. Enter `1` on the key screen and press **Enter** or click the arrow. After the splash, the example opens on `dashboard`, with searchable controls on `settings`. The default theme is light.

- Click the grabber or press **Ctrl + Space** to open Vindex. Try `sensitivity`, `get controller.layout` or `set controller.vibration off`.
- Double-click the drag bar beside the grabber to maximize or restore the window. Drag toward an edge or a corner to preview a snap region.
- Release **Left Ctrl** to hide or restore the example window.
- Press **Esc** or click the backdrop to close search.

## Install in your experience

Map the `src` directory to a `VineUI` ModuleScript in `ReplicatedStorage` through Rojo. Add a LocalScript to `StarterPlayerScripts` and require `VineUI` from there.

```luau
local VineUI = require("@game/ReplicatedStorage/VineUI")

local window = VineUI:createWindow({
    title = "vineui",
    status = "Ready",
    resizableWindow = true,
})

local settings = window:addTab({ id = "settings", title = "settings", icon = "settings" })
local controller = settings:addSection({ title = "controller" })

controller:addToggle("controller.vibration", {
    title = "Controller vibration",
    value = true,
    onChange = function(enabled)
        window:setStatus(enabled and "Vibration enabled" or "Vibration disabled", "idle")
    end,
})

settings:show()
```

## API at a glance

```text
VineUI
└── createWindow(config)
    ├── addTab(config)
    │   ├── addSection(config)
    │   ├── addColumns(config)
    │   ├── addToggle / addSlider / addDropdown / addInputBox / addButton
    │   └── addKeybind / addColorPicker / addDivider / addParagraph
    ├── toggleSearch()
    ├── jumpToOption(flag)
    └── destroy()
```

Errors from control callbacks and theme listeners are reported in Roblox Output. `VineUI.errors` keeps the latest 50 entries with their context, message, and time.

## Key system

Call `VineUI:createKeySystem(config)` before creating a window. The arrow button and Enter pass the trimmed input to `check(key)`. Returning `true` shows `Authenticated!` for one second, then closes the key screen and runs `callback()` once. A rejected key shows `Invalid Key` for one second before restoring the placeholder.

```luau
VineUI:createKeySystem({
    title = "<b>VineUI v0.3.0</b>\nKey System",
    check = function(key)
        return key == "1"
    end,
    onCopy = function()
        return copyLink()
    end,
    callback = function()
        local window = VineUI:createWindow({ title = "vineui" })
        window:addTab({ id = "dashboard", title = "dashboard" })
    end,
})
```

The example accepts `1` and simulates a successful copy by returning `true` from `onCopy`. While the check is pending, `createWindow` and `VineUI.new` reject attempts to create a window. Supply your own `copyLink` function to copy a link. The optional `onCopy` receives the current input and shows `Link copied` for one second on success. Return `false` if copying fails. Without `onCopy`, the button selects the input for manual copying. The default placeholder is `Enter Key`. The key screen supports `title`, `placeholder`, `theme`, `splashImage`, `parent`, and `displayOrder`.

## Splash screen

Pass `splashScreen` to `createWindow` to show the startup splash and run callbacks in order before the window opens. The optional `title` supports RichText and line breaks. It defaults to the library version and edition.

```luau
local window = VineUI:createWindow({
    splashScreen = {
        title = "<b>VineUI v0.3.0</b>\nFree Edition",
        loadSteps = {
            { "Loading User Data", function()
                task.wait(1)
                return true
            end },
            { "UI Loaded!", function() return true end },
        },
    },
})
```

Each step accepts a label and an optional callback. The last label stays visible for one second after its callback finishes. A callback that throws or returns `false` stops startup and leaves the main window hidden. Omit `splashScreen` or pass an empty `loadSteps` array to open the window immediately. The legacy top-level `loadSteps` works when `splashScreen` is omitted.

## Project structure

- `src` contains the library and its reusable elements.
- `main.luau` is the single-file bundle generated from `src`.
- `tests/test.client.luau` composes the dashboard and settings example for Rojo.
- `tests/test.luau` is the same example, loaded with `loadstring` and `game:HttpGet`.
- `tests/vindex.luau` checks the parser, suggestions, search index, dialog input and window and notification lifecycles with `lune run tests/vindex.luau`.
- `addons` holds the optional save manager, the bundler, and `addblank.py`.
- `assets` holds image files used by the example.
- `default.project.json` maps the library to `ReplicatedStorage.VineUI` and the example to `StarterPlayerScripts.VineUIExample`.

## Window API

| API | Description |
| --- | --- |
| `VineUI.version` | Library version string, currently `v0.3.0`. |
| `VineUI:createWindow(config)`, `VineUI.new(config)` | Create a window. Settings include `title`, `status`, `statusState`, `theme`, `blur`, `size` (UDim2), `resizableWindow`, `minimizeKey`, `parent`, `displayOrder`, `defaultTab`, `searchKey`, `searchModifier`, `vindexCommands`, `ghostText`, and `splashScreen`. |
| `VineUI:onOptionChanged(callback)`, `VineUI:onSearchHistoryChanged(callback)` | Listen for control value changes or recent search selections. Each returns a function that unsubscribes. |
| `VineUI:createKeySystem(config)` | Show a separate key entry screen. Requires `check(key)` and `callback()`. Returns the key screen's ScreenGui. |
| `config.splashScreen` | Startup splash settings with an optional RichText `title` and an ordered `loadSteps` array. |
| `config.splashImage` | Splash background image URI. Defaults to `rbxassetid://77365083344324`. Set to `false` or `""` to show the themed splash without an image. |
| `config.notificationImage` | Optional image URI for the notification background. |
| `window.home` | The built-in blank tab with ID `home`. Set `defaultTab = false` to supply the first tab yourself. |
| `window:addTab({ id, title, icon })` | Add a tab with an optional Lucide icon name. Tab IDs must be unique within the window. |
| `VineUI.getIcon(name, size, properties)` | Create an ImageLabel from [latte-soft/lucide-roblox](https://github.com/latte-soft/lucide-roblox). Size defaults to 20 pixels. Names ignore case and surrounding spaces. Optional properties override defaults and accept creator theme tags. Unknown names, invalid sizes and non-table properties return nil. |
| `window:showTab(id)`, `tab:show()` | Select a tab. The indicator slides between tabs while their contents crossfade. |
| `window:removeTab(id)`, `tab:destroy()` | Remove a tab and unregister its flags. |
| `window:setStatus(text, state?, failedAction?)`, `window:setStatusState(state, failedAction?)` | Update the status bar. `running` is green, `idle` is yellow, and `error` is red. In the error state, a supplied `failedAction` is displayed after “failed to” when space allows. |
| `window:setTheme(value)`, `window:onThemeChanged(callback)` | Apply a named theme (`"light"` or `"dark"`) or merge a table of `group.name` keys. The callback receives the base name and the resulting theme. |
| `window:getTheme()` | Read the current theme as a flat table with aliases already resolved. |
| `window:onDestroy(callback)` | Run a callback when the window is destroyed. Returns a function that removes it. |
| `window:setBlur(enabled)` | Toggle background blur. Set `blur = false` in the window config to start with blur off. |
| `window:setSize(size?)`, `window:setResizable(enabled)`, `window:toggleMaximize()` | Set the window size, enable edge and corner resizing, or maximize and restore the window. Call `setSize()` to restore responsive sizing. |
| `window:resetPosition()` | Center the window at its initial position and leave snap mode. |
| `window:dialog(config)` | Open a confirmation dialog with optional callbacks and a preference flag. |
| `window:notify({ title, text, duration })`, `window:clearNotifications()` | Show or clear stacked notifications. Set `duration = false` to keep a notification open until dismissed or closed with `:close()`. |
| `window:toggleSearch()`, `window:jumpToOption(flag)` | Toggle search or navigate directly to a flagged control. |
| `window:setSearchShortcut(key, modifier)` | Change the search shortcut. Pass `false` for `modifier` to use a single key. |
| `window:setVisibility(visible)` | Show or hide the window. |
| `window:close(options)` | Dismiss Vindex or the dialog, animate the window out, then release it. Returns `true` when closing starts and `false` if already closing or destroyed. |
| `window:destroy()` | Immediately release the window, its connections and all notifications. Calling it during `close()` cancels the animation and the closing notification. |

Each window has one notification stack in a separate `VineUINotifications` ScreenGui. Notifications stay visible while the window is hidden or its ScreenGui is disabled. With `minimizeKey` configured, hiding the window adds a regular **VineUI hidden** notification with the restore shortcut for 3.5 seconds. Showing the window dismisses that reminder.

By default, `window:close()` adds a **VineUI** notification with the message **Window closed.** after the fade. Use `window:close({ notify = false })` to skip it. The stack keeps its last theme and scale until all notifications finish closing, then destroys its ScreenGui. A notification with `duration = false` stays until dismissed or closed through its handle.

## Sections and controls

Tabs and sections provide the same control methods. Use `addSection({ title = "…" })` to group controls or create nested sections.

| Method | Common configuration |
| --- | --- |
| `addLabel(config)` | `text`, `textSize` |
| `addDivider()` | A themed horizontal line. |
| `addParagraph(config)` | Optional `title` and wrapped `text`. Update the body with `:setText(text)`. |
| `addKeybind(flag?, config)` | `value` accepts an `Enum.KeyCode` or its name. `onChange(key)` handles rebinding and `onPress(key)` handles activation. |
| `addColorPicker(flag?, config)` | `value` accepts a `Color3` or six-digit hex color. `onChange(color)` receives a `Color3`. |
| `addButton(config)` | `title`, `description`, `text`, `icon`, `onClick()`, `size`, `style` |
| `addToggle(flag?, config)` | `title`, `description`, `value`, `onChange(value)` |
| `addSlider(flag?, config)` | `title`, `description`, `min`, `max`, `step`, `value`, `onChange(value)`. Set `input = false` for a read-only progress bar that displays the percentage of the range. Update it through `:setValue(value)`. |
| `addDropdown(flag?, config)` | `title`, `description`, `options`, `value` (option index), `onChange(index, text)`. Set `multi = true` for multiple selections. |
| `addInputBox(flag?, config)` | `title`, `description`, `value`, `placeholder`, `width`, `onChange(text)` when the input loses focus |

Flagged controls return an object with `value` and `:setValue(value, notify)`. Pass `false` for `notify` to update the value without firing its callback.

Click a keybind and press a key to assign it. Escape cancels and Backspace clears the binding. Shortcuts run while the window is visible and no text box or search overlay is active. Click a color swatch to edit hue, saturation, brightness, or the hex value.

A multi-select dropdown accepts an array of indices or labels and stays open while you select items. Its `value` is an ordered array of indices. `onChange(indices, labels)` receives copies of both arrays. Use `:setValue({})` to clear the selection.

```luau
local actions = settings:addDropdown("actions", {
    title = "Enabled actions",
    options = { "Jump", "Sprint", "Crouch" },
    multi = true,
    value = { 1, 2 },
})
local progress = settings:addSlider({ title = "Progress", input = false, max = 100 })
progress:setValue(75)
```

## Layout and data elements

These methods are available on a tab, section, or column. The library provides the elements and the example supplies the page layouts and data.

| Method | Description |
| --- | --- |
| `addSection({ title, tone, padding })` | Group elements in a themed card. The title, theme key such as `"surface.panel"`, and padding are optional. |
| `addColumns({ weights, gap, minWidth })` | Return one container per weight. The columns stack vertically when they fall below the minimum width. |
| `addMetric({ title, text, detail })` | Display a headline figure and optional caption. Update it with `:setText(value, caption)`. |
| `addBarChart({ title, points, max, height })` | Plot nonnegative values from an array of `{ label, value, highlight? }` entries. Update it with `:setPoints(points)`. |
| `addDataTable({ title, columns, rows })` | Build a table from column definitions and arrays of cells. Each column accepts `title`, `weight`, and `align`. Update it with `:setRows(rows)`. |
| `addButton({ text, standalone = true, onClick })` | Place a button directly in a container for actions such as landing page navigation. |

## Custom themes and blur

Themes are flat tables whose keys carry the group, as in Zed themes and VS Code `colorCustomizations`: `group.name`, for example `surface.splash`, `color.accent` or `search.highlight`. The groups are `color`, `surface`, `notification`, `input`, `card`, `field`, `tab`, `button`, `resize`, `chart`, `text`, `slider`, `toggle`, `switch`, `status`, `search`, `dialog` and `snap`. A value can be another entry's key as a string (`["search.highlight"] = "color.accent"`); a string that is not an existing key is kept as is.

Pass a table of keys to `window:setTheme()` or the window's `theme` config. Each table updates only the supplied entries. A new window starts from light, and a named theme resets all entries. Use `window:getTheme()` to read the current values.

```luau
window:setTheme("dark")
window:setTheme({
    ["surface.card"] = VineUI.themes.light["surface.card"],
    ["color.accent"] = Color3.fromRGB(88, 200, 170),
})
window:setTheme({ ["surface.transparency"] = 0.1 })
window:setBlur(false)
```

Blur defaults to on. Turning it off makes the window, notification and search panel backgrounds opaque. Turning it on restores their theme transparency.

The splash, window, notifications, command search panel, and search backdrop use native Roblox `UIBlur`. Window and notification blur fades with their visibility. Both themes default to `notification.transparency = 0.2`. On clients without `UIBlur` or `Enum.UIBlurStrength`, the window, notifications, and panel use opaque backgrounds and the backdrop still fades.

Set `VineUI.themes.dark["card.transparency"] = 0.9` before creating a window, or call `window:setTheme("dark")` again to apply changes to an open window. Both themes expose `search.backdropTransparency` (default `0.75`), `surface.transparency` (default `0.2`), `search.transparency` (default `0.35`), `card.transparency`, `field.transparency`, `input.transparency`, `tab.hoverTransparency`, `button.hoverTransparency`, and `button.pressTransparency`. Values range from `0` (opaque) to `1` (invisible).

Control descriptions use `color.text` with `text.descriptionTransparency` (dark `0.25`, light `0.2`).

The unfilled slider track uses `slider.track` (black `#000000` in light, white `#FFFFFF` in dark). The off switch shares this base color through the `switch.off` alias. High transparency lets the background show through, so the shade of gray varies with the surface.

Both themes default to `slider.trackTransparency` of `0.88` and `toggle.offTransparency` of `0.85`. Hover lowers the track transparency by `0.08` and dragging lowers it by `0.16` from idle, clamped to `[0, 1]`. The slider fill, slider thumb and on switch use the accent color. The switch thumb uses `switch.thumb` (white).

Both themes use `search.command` for command row backgrounds, `search.commandText` for verbs and `search.commandDescription` for descriptions. They alias `search.highlight`, `color.text` and `color.muted` respectively. Command rows and control results share the selected and idle transparency settings.

Both themes alias `search.ghost` to `color.muted`. Override it with a color or another theme key to change the autocomplete text. The search panel uses zero transparency when blur is unavailable or disabled.

Both themes alias `dialog.surface` to `surface.search`, `dialog.stroke` to `color.stroke` and `dialog.transparency` to `search.transparency` (default `0.35`). In dark, `dialog.strokeTransparency` aliases `search.strokeTransparency` (`0.2`). In light, the dialog stroke is opaque (`0`). The panel is fully opaque when blur is disabled or unavailable. With blur enabled, use a lower `dialog.transparency` to reduce the visibility of text behind the dialog.

The buttons have rounded corners and use `color.accent` for both `dialog.button` and `dialog.focus`. Both themes use the following background transparencies. Hover preserves keyboard focus. Releasing a mouse click or touch inside the button confirms the choice. Both `dialog.buttonText` and `dialog.focusText` alias `color.text` by default.

| Button state | Idle | Hover | Press |
| --- | --- | --- | --- |
| Unfocused | `dialog.buttonTransparency` (0.9) | `dialog.buttonHoverTransparency` (0.78) | `dialog.buttonPressTransparency` (0.65) |
| Focused | `dialog.focusTransparency` (0.55) | `dialog.focusHoverTransparency` (0.43) | `dialog.focusPressTransparency` (0.3) |

The 30-pixel preference row stays transparent. The box keeps its current appearance on hover. Toggling the preference fades and scales the checkmark. The unchecked box uses `dialog.checkbox` (`surface.field`) with `dialog.checkboxTransparency` (`1`) and a one-pixel `dialog.checkboxStroke` (`color.muted`). When checked, the fill and border use `dialog.checkboxChecked` (`color.accent`), the fill uses `dialog.checkboxCheckedTransparency` (`0`), and the icon uses `dialog.check` (`color.onAccent`).

## Search and flags

Register a toggle, slider, dropdown, keybind, color picker, or input box for search by passing a flag as its first argument. Flags are optional and must be unique across active windows created by the same library instance. Call `addButton(config)` for action buttons.

Flag names cannot contain `:` because it is reserved for future property syntax. You can use dots, spaces, double quotes, underscores and Unicode characters in flag names. Titles, labels and values can contain `:`.

```luau
local vibration = VineUI.options["controller.vibration"]
vibration:setValue(false)
window:jumpToOption(vibration.flag)

window:setSearchShortcut(Enum.KeyCode.K, Enum.KeyCode.LeftControl)
```

Search matches control titles and flags in the current window. Only controls attached to a tab appear in search, flag suggestions and ghost text. For an option without a control, type its full flag to use `get`, `set` or `reset`. A result such as `Found in settings/controller` shows the control’s tab and section. Selecting a result opens the tab, centers the control as far as the scroll limits allow, and flashes its outline twice. An empty query shows suggestions and recent results. `VineUI.searchHistory` keeps up to 10 recently selected flags in memory. The save manager restores recent selections for the saved window or across all windows when created without a window.

## Vindex

Open Vindex with **Ctrl + Space** or the configured search shortcut. If the window is hidden, the shortcut restores it and opens Vindex at the same time. **Esc** dismisses the panel.

Vindex ignores leading whitespace in commands and searches. It matches control names and flags. Commands match only when the verb starts with your query. Search ignores case and skips descriptions and tab paths. Commands appear above matching controls. Within each group, recently used entries come first. Other controls rank by exact match, prefix and then word matches.

**Up** and **Down** move only the highlight. You can also highlight a row with the mouse. Ghost text follows the highlighted row and requires an exact, case-sensitive prefix. **Right** at the end of the input works like **Tab**. Elsewhere, **Right** moves the cursor. **Enter** acts on the highlighted row.

An empty query or one containing only spaces shows only controls. Enter does nothing when the input contains only spaces. **recent** lists up to 10 recent selections, followed by **suggested**. The first available row is highlighted and **Enter** opens its control when the input is empty. The placeholder stays visible, ghost text is hidden and **Tab** and **Right** leave the input empty. Type a command prefix to see matching verbs.

After a verb and a space, **recent** lists flags successfully used with that verb. **suggested** shows other flags. Type part of a flag to see one **results** group with that verb’s recent matches first. For `reset`, this includes `size` and `position`.

- On a command such as `d` or `delete`, **Enter** and **Tab** complete the highlighted verb and add a space to browse flags. For `hide`, `maximize` and `close`, **Enter** runs the action and **Tab** only fills the verb.
- On a flag, **Tab** fills its quoted name when needed. **Enter** runs `get`, `reset` or `delete` with the highlighted flag. Both keys add a space after a `set` flag to show values. If no flag matches, the list shows **No matching flag** and **Enter** leaves the query in place.
- On a value, **Tab** completes the selection and **Enter** applies it. Press **Enter** after typing a free-form value to submit it. Invalid values produce a Vindex error and preserve the current value.

Type `set <flag>` followed by a space to see the **value** list. Toggles show `true` then `false`, dropdowns follow their option order, keybinds list key names alphabetically and color pickers show the current hex color. Current values carry the label **selected** and defaults carry **default**. A value that is both shows only **default**.

With the value empty, Vindex highlights the first current value in list order, including for multi-select dropdowns. If none is listed, it highlights the first row. Typing a value prefix filters the list and highlights the first match. An exact match moves to the top during filtering.

Verb and flag lookup ignores case. Use exact capitalization for ambiguous flags and double quotes around flags containing spaces.

| Command | Action |
| --- | --- |
| `set <flag> <value>` | Apply a value using the control's normal change callbacks. |
| `get <flag>` | Show the current value. |
| `reset <flag>` | Restore the control's initial value, including multi-select choices. |
| `reset size` | Restore responsive sizing. |
| `reset position` | Center the window. |
| `delete <flag>` | Confirm removal of a control for this session. Code holding a reference to it may fail. |
| `hide` | Close Vindex, hide the window and show a reminder for the configured minimize key. |
| `maximize` | Maximize or restore the window. |
| `close` | Ask “Are you sure you want to close this window?” every time before destroying the window and its controls. |

The words `size` and `position` take precedence over same-named flags in `reset`. Use `set` for those controls. Deletion unregisters the flag and disconnects the control. The save manager preserves the saved value for a future session.

Type a space after the flag in a `set` command to see value suggestions. Toggles offer `true` and `false`. Dropdowns list their labels. Sliders show the range and current number. Color pickers show the hex format and current color. Keybinds list key names with the current key first. Inputs show a text hint.

| Control | Value |
| --- | --- |
| Toggle | `true`, `false`, `on` or `off` |
| Slider | A finite number. The slider clamps to its range and rounds to its step. Vindex reports the resulting value and any clamping. |
| Dropdown | An option label. Quote labels containing spaces or commas. Double a quote inside a quoted label. |
| Multi-select | Comma-separated option labels. The list replaces the selection. |
| Input box | The rest of the line. Use `""` to clear the text. |
| Color picker | Six hex digits with an optional leading `#`. |
| Keybind | An `Enum.KeyCode` name such as `LeftControl` or `None`. |

Try these commands in either example.

```text
get controller.sensitivity
set controller.sensitivity 40
reset window.resizable
set example.volume 80
reset example.volume
delete example.volume
reset size
reset position
set dashboard.period "Last 7 days"
set controller.actions Jump, Sprint
set accessibility.profile My profile
set accessibility.captionColor #7C83FD
set window.notificationKey N
```

Vindex shows command results and errors in notifications. Successful `hide` and `close` commands use the window’s own notifications. Per-verb flag rankings stay in memory until the window is destroyed. Recent control selections use the existing save manager.

Set `vindexCommands = false` or `ghostText = false` in the window config to disable commands or autocomplete independently. The `search.ghost` theme key controls the suffix color.

## Optional add-ons

### Confirmation dialogs

`window:dialog(config)` shares the search backdrop, blur and fade. Opening it hides the search panel. Closing it dismisses the overlay. It returns `true` when the dialog opens and `false` if a dialog is already active, the window is unavailable or the supplied preference flag is invalid. Use `title`, `description`, optional `yesText` and `noText`, and optional `onYes` and `onNo` callbacks.

```luau
window:dialog({
    title = "Reset the window size?",
    description = "Restore responsive sizing.",
    onYes = function()
        window:setSize()
    end,
})
```

**Yes** is on the left and starts focused. **No** is on the right. The dialog grows with its content. Long text scrolls above the buttons. **Tab** and the arrow keys switch between the buttons. **Enter** activates the focused button. **Esc** and a click outside choose **No**. Pass `rememberFlag` with a boolean option in the same window to show **Don't ask again**. Checking it and choosing **Yes** sets the flag to `true`.

The Vindex `close` command always asks “Are you sure you want to close this window?” The dialog has no checkbox.

For `delete`, checking **Don't ask again** and choosing **Yes** sets `dont_ask_again.delete` to `true` and skips future delete prompts in that window. **No**, **Esc** and clicking outside leave the flag unchanged. The flag defaults to `false`. Use `get dont_ask_again.delete` to inspect it, or `set dont_ask_again.delete false` or `reset dont_ask_again.delete` to restore the prompt. Vindex hides the built-in flag from search and protects it from deletion.

The example’s **Confirmations** section has one toggle, **Skip delete confirmation**. A toggle with the same flag shares the current preference, including a restored value.

## Save manager

The standalone example loads `addons/saveManager.luau` after registering its controls. File storage requires `isfile`, `readfile`, and `writefile`. The default filename is `VineUI-<PlaceId>-<UserId>.json`. Use `file` to choose a different path for each profile or window.

```luau
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/addons/saveManager.luau"))()
local saves = SaveManager.new(VineUI, { window = window })
local ok, reason = saves:load()
if not ok then
    warn(reason)
end
```

The manager saves flagged control values and restores them through their setters. It also saves `dont_ask_again.delete` for each window. Vindex uses the same flag name in every window. The first available storage key in `VineUI.options` uses the plain name, followed by `.2`, `.3` and higher suffixes for simultaneous windows. Create windows in a consistent order to restore their preferences.

The manager ignores unknown keys. It stores key names, hex colors, and multi-select labels, and reads legacy flat JSON saves. Both modes save recent search selections for controls with saving enabled. A scoped manager also saves the window theme, including custom colors and transparency, the blur setting, selected tab, resizing preference, dimensions, position and snap edge. The key entry screen is separate from saved settings.

Use `save = false` to exclude transient or private controls. Read-only sliders are excluded by default. Changes are debounced for 0.5 seconds. Call `:save()` to write immediately or `:destroy()` to disconnect and cancel pending writes. Both `window:close()` and `window:destroy()` flush pending changes when the window is released.

For custom storage, supply both `read()` and `write(json)` in the config. The reader returns a JSON string or nil. Return false from the writer to report a failed write.

### Blank-line formatter

`addons/addblank.py` inserts blank lines between logical blocks in `.luau` files. It only adds blank lines and checks that no other content changes before it writes. Run it without flags for a dry run, with `--diff` to preview, and with `--write` to apply. Run `stylua` afterwards, which keeps single blank lines.

```powershell
python addons/addblank.py --write src addons
```

### Single-file bundler

Rojo sync works directly with the source tree. To generate a standalone Luau module on demand, run:

```powershell
python addons/bundler.py name=VineUI input=src output=main.luau
```

Run `python addons/checkRequires.py` to check import paths and casing against the source tree and Rojo example. The bundle resolves local string paths such as `./button`, `../modules/creator`, and `@self/components/window` within its module tree. The example and save manager are separate files.

## Contributing

Run the example in Studio and check the affected controls in both themes. Include reproduction steps for bugs and a short description of how you tested each change. Regenerate `main.luau` after editing `src`.

## License

[MIT](LICENSE)
