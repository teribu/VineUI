<div align="center">

# VineUI Library

**A themed, searchable, snap-aware UI library for Roblox.**
Draggable and resizable windows, light and dark themes, flagged controls with built-in search, and dashboard elements, in plain Luau.

Made by [**@teribu**](https://github.com/teribu/)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Version](https://img.shields.io/badge/version-0.1.0-6c63ff)
![Luau](https://img.shields.io/badge/language-Luau-00a2ff)
![Rojo](https://img.shields.io/badge/Rojo-7.8.1-e23636)

[Preview](#preview) · [Features](#features) · [Quick start](#quick-start) · [API](#window-api) · [Changelog](CHANGELOG.md) · [Author](https://github.com/teribu/)

</div>

---

## Preview

[![VineUI showcase](https://img.youtube.com/vi/fKnPTKlnRbo/hqdefault.jpg)](https://youtu.be/fKnPTKlnRbo)

*Click the image to watch the showcase video.*

## Features

- **Windows that behave like windows.** Drag, resize from any edge or corner, double-click the drag bar to maximize, and drag to an edge to snap, with a live preview of the target region.
- **Responsive scaling.** The window scales uniformly to 60% of the viewport by default and shrinks to fit the shorter axis.
- **Light and dark themes**, switchable at runtime with `window:setTheme()`. Every surface, card, field and button transparency is adjustable.
- **Built-in search.** Give a control a flag and it becomes searchable. Press **Ctrl + Space**, pick a result, and the window opens the tab, scrolls to the control and flashes its outline.
- **Controls:** toggles, sliders (drag or type a value), dropdowns, input boxes, buttons, labels, plus nested sections.
- **Dashboard elements:** responsive columns, metrics, bar charts and data tables.
- **Notifications, splash screen and status bar.** Stacked notifications, an ordered startup loader, and a status bar with running, idle and error states.
- **Safe by default.** Errors in control callbacks are caught and reported in Output, and `VineUI.errors` keeps the latest 50. Destroying a window disconnects everything it created.
- **Optional save manager** that persists flagged control values through your own storage adapter.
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

The default splash and notification images require access to the Roblox assets listed under Window API. Verify that each asset is public or that your experience has permission to use it.

## Run the example

Run `rojo build default.project.json -o Example.rbxl` from the repository root. Open `Example.rbxl` in Roblox Studio, then run `rojo serve default.project.json` and connect with the Rojo plugin. Press **Play (F5)**. The example opens on `dashboard`, with searchable controls on `settings`. The default theme is light.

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
    │   └── addToggle / addSlider / addDropdown / addInputBox / addButton
    ├── toggleSearch()
    ├── jumpToOption(flag)
    └── destroy()
```

Errors from control callbacks and theme listeners are reported in Roblox Output. `VineUI.errors` keeps the latest 50 entries with their context, message, and time.

## Splash screen

Pass `loadSteps` to `createWindow` to show the startup splash and run callbacks in order before the window opens.

```luau
local window = VineUI:createWindow({
    loadSteps = {
        { "Loading User Data", function()
            task.wait(1)
            return true
        end },
        { "UI Loaded!", function() return true end },
    },
})
```

Each step accepts a label and an optional callback. The last label stays visible for one second after its callback finishes. A callback that throws or returns `false` stops startup and leaves the main window hidden. Omit `loadSteps` to open the window immediately.

## Project structure

- `src` contains the library and its reusable elements.
- `main.luau` is the single-file bundle generated from `src`.
- `tests/test.client.luau` composes the dashboard and settings example for Rojo.
- `tests/test.luau` is the same example, loaded with `loadstring` and `game:HttpGet`.
- `assets` holds image files used by the example.
- `default.project.json` maps the library to `ReplicatedStorage.VineUI` and the example to `StarterPlayerScripts.VineUIExample`.

## Window API

| API | Description |
| --- | --- |
| `VineUI:createWindow(config)`, `VineUI.new(config)` | Create a window. Settings include `title`, `status`, `statusState`, `theme`, `size` (UDim2), `resizableWindow`, `minimizeKey`, `parent`, `displayOrder`, `defaultTab`, `searchKey`, `searchModifier`, and `loadSteps`. |
| `config.splashImage` | Splash background image URI. Defaults to `rbxassetid://77365083344324`. Set to `false` or `""` to skip the image and keep the solid background. |
| `config.notificationImage` | Notification background image URI. Defaults to `rbxassetid://125154930226274`. Set to `false` or `""` to keep only the themed background. |
| `window.home` | The built-in blank tab with ID `home`. Set `defaultTab = false` to supply the first tab yourself. |
| `window:addTab({ id, title })` | Add a tab and return its object. Tab IDs must be unique within the window. |
| `window:showTab(id)`, `tab:show()` | Select a tab. The indicator slides between tabs while their contents crossfade. |
| `window:removeTab(id)`, `tab:destroy()` | Remove a tab and unregister its flags. |
| `window:setStatus(text, state?, failedAction?)`, `window:setStatusState(state, failedAction?)` | Update the status bar. `running` is green, `idle` is yellow, and `error` is red. In the error state, a supplied `failedAction` is displayed after “failed to” when space allows. |
| `window:setTheme(name)`, `window:onThemeChanged(callback)` | Switch between `dark` and `light`, or subscribe to theme changes. |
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
| `addButton(config)` | `title`, `description`, `text`, `onClick()`, `size`, `style` |
| `addToggle(flag?, config)` | `title`, `description`, `value`, `onChange(value)` |
| `addSlider(flag?, config)` | `title`, `description`, `min`, `max`, `step`, `value`, `onChange(value)`. Drag the thumb or type a number into the value field and press Enter. |
| `addDropdown(flag?, config)` | `title`, `description`, `options`, `value` (option index), `onChange(index, text)` |
| `addInputBox(flag?, config)` | `title`, `description`, `value`, `placeholder`, `width`, `onChange(text)` when the input loses focus |

Toggles, sliders, dropdowns, and input boxes return an object with `value` and `:setValue(value, notify)`. Pass `false` for `notify` to update the value without firing its callback.

## Layout and data elements

These methods are available on a tab, section, or column. The library provides the elements and the example supplies the page layouts and data.

| Method | Description |
| --- | --- |
| `addSection({ title, tone, padding })` | Group elements in a themed card. The title, theme token, and padding are optional. |
| `addColumns({ weights, gap, minWidth })` | Return one container per weight. The columns stack vertically when they fall below the minimum width. |
| `addMetric({ title, text, detail })` | Display a headline figure and optional caption. Update it with `:setText(value, caption)`. |
| `addBarChart({ title, points, max, height })` | Plot nonnegative values from an array of `{ label, value, highlight? }` entries. Update it with `:setPoints(points)`. |
| `addDataTable({ title, columns, rows })` | Build a table from column definitions and arrays of cells. Each column accepts `title`, `weight`, and `align`. Update it with `:setRows(rows)`. |
| `addButton({ text, standalone = true, onClick })` | Place a button directly in a container for actions such as landing page navigation. |

## Theme transparency

Set `VineUI.themes.dark.cardTransparency = 0.9` before creating a window, or call `window:setTheme("dark")` again to apply changes to an open window. Both themes expose `surfaceTransparency` (default `0`), `cardTransparency`, `fieldTransparency`, `inputTransparency`, `hoverTabTransparency`, `buttonHoverTransparency`, and `buttonPressTransparency`. Values range from `0` (opaque) to `1` (invisible).

## Search and flags

Register a toggle, slider, dropdown, or input box for search by passing a flag as its first argument. Flags are optional and must be unique across active windows created by the same library instance. Call `addButton(config)` for action buttons.

```luau
local vibration = VineUI.options["controller.vibration"]
vibration:setValue(false)
window:jumpToOption(vibration.flag)

window:setSearchShortcut(Enum.KeyCode.K, Enum.KeyCode.LeftControl)
```

Search matches control titles and flags in the current window. A result such as `Found in settings/controller` shows the control’s tab and section. Selecting a result opens the tab, scrolls to the control, and flashes its outline twice. An empty query shows suggestions and recent results. `VineUI.searchHistory` keeps up to 10 recently selected flags in memory for the current session.

## Optional add-ons

### Save manager

`addons/saveManager.luau` saves flagged control values through a storage adapter. In the example Rojo project, require it as `ReplicatedStorage.VineUISaveManager`. Register the controls before calling `:load()`.

```luau
local SaveManager = require(replicatedStorage:WaitForChild("VineUISaveManager"))
local sessionJson

local saves = SaveManager.new(VineUI, {
    window = window,
    read = function() return sessionJson end,
    write = function(json) sessionJson = json end,
})
saves:load()
```

This adapter stores data for the current session. Supply your own read and write callbacks for persistent storage, such as a game-managed server API. The add-on uses the controls' current `value` and replays their callbacks when loading. It queues saves after flagged changes made with notifications enabled. Call `:save()` to write immediately, or `:destroy()` to disconnect and cancel a pending write.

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
