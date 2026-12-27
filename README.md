<div align="center">

# VineUI Library

**A themed, searchable, snap-aware UI library for Roblox.**
Draggable and resizable windows, light and dark themes, flagged controls with built-in search, and dashboard elements, in plain Luau.

Made by [**@teribu**](https://github.com/teribu/)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-v0.2.0-6c63ff)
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
- **Built-in search.** Give a control a flag and it becomes searchable. Press **Ctrl + Space**, pick a result, and the window opens the tab, scrolls to the control and flashes its outline.
- **Controls:** toggles, sliders (drag or type a value, or read-only progress), single and multi-select dropdowns, input boxes, buttons, keybinds, HSV and hex color pickers, labels, paragraphs, dividers, plus nested sections.
- **Dashboard elements:** responsive columns, metrics, bar charts and data tables.
- **Key system.** `VineUI:createKeySystem()` shows a separate key entry screen and runs a callback once the key passes.
- **Notifications, splash screen and status bar.** Stacked notifications, an ordered startup loader, and a status bar with running, idle and error states.
- **Safe by default.** Errors in control callbacks are caught and reported in Output, and `VineUI.errors` keeps the latest 50. Destroying a window disconnects everything it created.
- **Optional save manager** that persists flagged controls and window preferences using local files or a storage adapter.
- **Two ways to use it:** map the source with Rojo, or load a single bundled file with `loadstring`.

## Quick start

### Option A: loadstring

In a Roblox client environment that supports `loadstring` and `game:HttpGet`, load the bundle directly without Rojo. See [tests/test.luau](tests/test.luau) for the full example.

```luau
local VineUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/main.luau"))()

local window = VineUI:createWindow({
    title = "VineUI Library",
    status = "Ready",
})
```

### Option B: Rojo

Map the `src` directory to a `VineUI` ModuleScript in `ReplicatedStorage`, then require it from a LocalScript. The full steps are under [Install in your experience](#install-in-your-experience).

### A small window

```luau
local window = VineUI:createWindow({
    title = "My hub",
    status = "Ready",
    theme = "dark",
    minimizeKey = Enum.KeyCode.RightControl,
})

local settings = window:addTab({ id = "settings", title = "settings" })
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

- Click the grabber or press **Ctrl + Space** to open search. Try `sensitivity` or `controller.layout`.
- Double-click the drag bar beside the grabber to maximize or restore the window. Drag toward an edge or a corner to preview a snap region.
- Release **Left Ctrl** to hide or restore the example window.
- Press **Esc** or click the backdrop to close search.

## Install in your experience

Map the `src` directory to a `VineUI` ModuleScript in `ReplicatedStorage` through Rojo. Add a LocalScript to `StarterPlayerScripts` and require `VineUI` from there.

```luau
local replicatedStorage = game:GetService("ReplicatedStorage")
local VineUI = require(replicatedStorage:WaitForChild("VineUI"))

local window = VineUI:createWindow({
    title = "vineui",
    status = "Ready",
    resizableWindow = true,
})

local settings = window:addTab({ id = "settings", title = "settings" })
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
    title = "<b>VineUI v0.2.0</b>\nKey System",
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
        title = "<b>VineUI v0.2.0</b>\nFree Edition",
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
- `addons` holds the optional save manager, the bundler, and `addblank.py`.
- `assets` holds image files used by the example.
- `default.project.json` maps the library to `ReplicatedStorage.VineUI` and the example to `StarterPlayerScripts.VineUIExample`.

## Window API

| API | Description |
| --- | --- |
| `VineUI.version` | Library version string, currently `v0.2.0`. |
| `VineUI:createWindow(config)`, `VineUI.new(config)` | Create a window. Settings include `title`, `status`, `statusState`, `theme`, `blur`, `size` (UDim2), `resizableWindow`, `minimizeKey`, `parent`, `displayOrder`, `defaultTab`, `searchKey`, `searchModifier`, and `splashScreen`. |
| `VineUI:onOptionChanged(callback)`, `VineUI:onSearchHistoryChanged(callback)` | Listen for control value changes or recent search selections. Each returns a function that unsubscribes. |
| `VineUI:createKeySystem(config)` | Show a separate key entry screen. Requires `check(key)` and `callback()`. Returns the key screen's ScreenGui. |
| `config.splashScreen` | Startup splash settings with an optional RichText `title` and an ordered `loadSteps` array. |
| `config.splashImage` | Splash background image URI. Defaults to `rbxassetid://77365083344324`. Set to `false` or `""` to show the themed splash without an image. |
| `config.notificationImage` | Optional image URI for the notification background. |
| `window.home` | The built-in blank tab with ID `home`. Set `defaultTab = false` to supply the first tab yourself. |
| `window:addTab({ id, title })` | Add a tab and return its object. Tab IDs must be unique within the window. |
| `window:showTab(id)`, `tab:show()` | Select a tab. The indicator slides between tabs while their contents crossfade. |
| `window:removeTab(id)`, `tab:destroy()` | Remove a tab and unregister its flags. |
| `window:setStatus(text, state?, failedAction?)`, `window:setStatusState(state, failedAction?)` | Update the status bar. `running` is green, `idle` is yellow, and `error` is red. In the error state, a supplied `failedAction` is displayed after “failed to” when space allows. |
| `window:setTheme(value)`, `window:onThemeChanged(callback)` | Apply a named theme (`"light"` or `"dark"`) or merge a table of `group.name` keys. The callback receives the base name and the resulting theme. |
| `window:getTheme()` | Read the current theme as a flat table with aliases already resolved. |
| `window:onDestroy(callback)` | Run a callback when the window is destroyed. Returns a function that removes it. |
| `window:setBlur(enabled)` | Toggle background blur. Set `blur = false` in the window config to start with blur off. |
| `window:setSize(size?)`, `window:setResizable(enabled)`, `window:toggleMaximize()` | Set the window size, enable edge and corner resizing, or maximize and restore the window. Call `setSize()` to restore responsive sizing. |
| `window:notify({ title, text, duration })`, `window:clearNotifications()` | Show or clear stacked notifications. Set `duration = false` to keep a notification open until dismissed or closed with `:close()`. |
| `window:toggleSearch()`, `window:jumpToOption(flag)` | Toggle search or navigate directly to a flagged control. |
| `window:setSearchShortcut(key, modifier)` | Change the search shortcut. Pass `false` for `modifier` to use a single key. |
| `window:setVisibility(visible)`, `window:destroy()` | Show or hide the window, or dispose of the window and its connections. |

## Sections and controls

Tabs and sections provide the same control methods. Use `addSection({ title = "…" })` to group controls or create nested sections.

| Method | Common configuration |
| --- | --- |
| `addLabel(config)` | `text`, `textSize` |
| `addDivider()` | A themed horizontal line. |
| `addParagraph(config)` | Optional `title` and wrapped `text`. Update the body with `:setText(text)`. |
| `addKeybind(flag?, config)` | `value` accepts an `Enum.KeyCode` or its name. `onChange(key)` handles rebinding and `onPress(key)` handles activation. |
| `addColorPicker(flag?, config)` | `value` accepts a `Color3` or six-digit hex color. `onChange(color)` receives a `Color3`. |
| `addButton(config)` | `title`, `description`, `text`, `onClick()`, `size`, `style` |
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

Themes are flat tables whose keys carry the group, as in Zed themes and VS Code `colorCustomizations`: `group.name`, for example `surface.splash`, `color.accent` or `search.highlight`. The groups are `color`, `surface`, `notification`, `input`, `card`, `field`, `tab`, `button`, `resize`, `chart`, `switch`, `status`, `search` and `snap`. A value can be another entry's key as a string (`["search.highlight"] = "color.accent"`); a string that is not an existing key is kept as is.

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

Set `VineUI.themes.dark["card.transparency"] = 0.9` before creating a window, or call `window:setTheme("dark")` again to apply changes to an open window. Both themes expose `surface.transparency` (default `0.2`), `search.transparency` (default `0.35`), `card.transparency`, `field.transparency`, `input.transparency`, `tab.hoverTransparency`, `button.hoverTransparency`, and `button.pressTransparency`. Values range from `0` (opaque) to `1` (invisible).

## Search and flags

Register a toggle, slider, dropdown, keybind, color picker, or input box for search by passing a flag as its first argument. Flags are optional and must be unique across active windows created by the same library instance. Call `addButton(config)` for action buttons.

```luau
local vibration = VineUI.options["controller.vibration"]
vibration:setValue(false)
window:jumpToOption(vibration.flag)

window:setSearchShortcut(Enum.KeyCode.K, Enum.KeyCode.LeftControl)
```

Search matches control titles and flags in the current window. A result such as `Found in settings/controller` shows the control’s tab and section. Selecting a result opens the tab, scrolls to the control, and flashes its outline twice. An empty query shows suggestions and recent results. `VineUI.searchHistory` keeps up to 10 recently selected flags in memory. The save manager restores recent selections for the saved window or across all windows when created without a window.

## Optional add-ons

### Save manager

The standalone example loads `addons/saveManager.luau` after registering its controls. File storage requires `isfile`, `readfile`, and `writefile`. The default filename is `VineUI-<PlaceId>-<UserId>.json`. Use `file` to choose a different path for each profile or window.

```luau
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/addons/saveManager.luau"))()
local saves = SaveManager.new(VineUI, { window = window })
local ok, reason = saves:load()
if not ok then
    warn(reason)
end
```

The manager saves flagged control values and restores them through their setters. It stores key names, hex colors, and multi-select labels, and reads legacy flat JSON saves. Both modes save recent search selections for controls with saving enabled. A scoped manager also saves the window theme, including custom colors and transparency, the blur setting, selected tab, resizing preference, dimensions, position and snap edge. The key entry screen is separate from saved settings.

Use `save = false` to exclude transient or private controls. Read-only sliders are excluded by default. Changes are debounced for 0.5 seconds. Call `:save()` to write immediately or `:destroy()` to disconnect and cancel pending writes. Closing a window through `:destroy()` flushes pending changes first.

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

The bundle creates a module tree at runtime and resolves local `require(script...)` calls within it. The example and save manager are separate files.

## Contributing

Run the example in Studio and check the affected controls in both themes. Include reproduction steps for bugs and a short description of how you tested each change. Regenerate `main.luau` after editing `src`.

## License

[MIT](LICENSE)
