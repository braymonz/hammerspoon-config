# WindowLayouts.spoon

Named multi-app window layouts. Each layout positions a set of apps on a
specific monitor with a single hotkey. Register as many layouts as you need.

## How It Works

1. Press the hotkey for a layout
2. All apps in the layout are launched (if not already running)
3. After a short delay, each app's windows are positioned on the target monitor

## Usage

```lua
local WindowLayouts = hs.loadSpoon("WindowLayouts")

WindowLayouts.hyper = {"cmd", "alt", "ctrl"}
WindowLayouts.launchDelay = 1.0  -- seconds

WindowLayouts.layouts = {
    Ableton = {
        hotkey  = "M",
        monitor = "G27QC (1)",
        apps    = {
            {
                name       = "Live",
                launchName = "Ableton Live 12 Suite",
                position   = { x = 0, y = 0.13, w = 1, h = 0.87 },
            },
            {
                name       = "MiniMeters",
                launchName = "MiniMeters",
                position   = { x = 0, y = 0, w = 1, h = 0.13 },
                activate   = true,
            },
        },
    },
}

WindowLayouts:start()
```

## Adding More Layouts

Just add another entry to the `layouts` table:

```lua
WindowLayouts.layouts = {
    Ableton = { ... },

    Coding = {
        hotkey  = "P",
        monitor = "Built-in Retina Display",
        apps    = {
            { name = "Code",     position = { x = 0,   y = 0, w = 0.6, h = 1 } },
            { name = "Terminal", position = { x = 0.6, y = 0, w = 0.4, h = 1 } },
        },
    },

    Streaming = {
        hotkey  = "S",
        monitor = "G27QC (2)",
        apps    = {
            { name = "OBS",     position = { x = 0,   y = 0, w = 0.7, h = 1 } },
            { name = "Discord", position = { x = 0.7, y = 0, w = 0.3, h = 1 } },
        },
    },
}
```

## App Entry Options

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Process name (what Hammerspoon sees at runtime) |
| `launchName` | No | App name used for launching (defaults to `name`) |
| `position` | Yes | `{ x, y, w, h }` — fractions of the monitor (0–1) |
| `activate` | No | Bring the window to front before positioning |

## API

| Method | Description |
|--------|-------------|
| `applyLayout(name)` | Position all apps in the named layout |
| `launchAndApply(name)` | Launch apps if needed, then apply layout |
| `start()` | Bind hotkeys for all layouts |
| `stop()` | Unbind all hotkeys |

## Tips

**Find your monitor name:**
```lua
for _, s in ipairs(hs.screen.allScreens()) do print(s:name()) end
```

**Find an app's process name:**
```lua
for _, a in ipairs(hs.application.runningApplications()) do print(a:name()) end
```
