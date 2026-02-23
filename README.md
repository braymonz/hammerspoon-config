# Hammerspoon Config

My personal [Hammerspoon](https://www.hammerspoon.org/) configuration for macOS automation, built with a modular Spoon architecture.

## Features

| Spoon | Description |
|-------|-------------|
| **WindowManager** | VIM-style window management (halves, quarters, thirds, multi-monitor) |
| **WindowLayouts** | Named multi-app layouts on specific monitors (e.g. Ableton + MiniMeters) |

*More spoons coming soon...*

## Installation

### Prerequisites
1. Install [Hammerspoon](https://www.hammerspoon.org/)
2. Grant Accessibility permissions when prompted

### Setup
```bash
# Backup existing config (if any)
mv ~/.hammerspoon ~/.hammerspoon.backup

# Clone this repo
git clone https://github.com/YOUR_USERNAME/hammerspoon-config.git ~/.hammerspoon

# Reload Hammerspoon (or launch it)
```

## Project Structure

```
~/.hammerspoon/
├── init.lua                     # Main config - loads and configures spoons
├── Spoons/
│   ├── WindowManager.spoon/     # Window management
│   │   ├── init.lua
│   │   └── README.md
│   └── WindowLayouts.spoon/     # Named multi-app layouts
│       ├── init.lua
│       └── README.md
├── .gitignore
└── README.md
```

## Configuration

All configuration lives in `init.lua`. Each spoon is loaded and configured there:

```lua
local config = {
    hyper = {"cmd", "alt", "ctrl"},  -- Global modifier keys
    -- ... feature-specific settings
}

-- Load spoons
local WindowManager = hs.loadSpoon("WindowManager")
WindowManager.hyper = config.hyper
WindowManager:start()
```

---

## Spoons

### WindowManager

VIM-style window management with instant snapping.

<details>
<summary><strong>Keyboard Shortcuts</strong></summary>

All shortcuts use **Hyper** = `Cmd + Alt + Ctrl`

#### Halves
| Shortcut | Action |
|----------|--------|
| `Hyper + H` | Left half |
| `Hyper + L` | Right half |
| `Hyper + K` | Top half |
| `Hyper + J` | Bottom half |

#### Quarters
| Shortcut | Action |
|----------|--------|
| `Hyper + Y` | Top-left |
| `Hyper + U` | Top-right |
| `Hyper + B` | Bottom-left |
| `Hyper + N` | Bottom-right |

#### Thirds
| Shortcut | Action |
|----------|--------|
| `Hyper + D` | Left third |
| `Hyper + F` | Center third |
| `Hyper + G` | Right third |
| `Hyper + E` | Left two-thirds |
| `Hyper + T` | Right two-thirds |

#### Sizing & Screens
| Shortcut | Action |
|----------|--------|
| `Hyper + Return` | Maximize |
| `Hyper + C` | Center |
| `Hyper + -` | Shrink |
| `Hyper + =` | Grow |
| `Hyper + [` | Left screen |
| `Hyper + ]` | Right screen |
| `Hyper + O` | Next screen |

</details>

<details>
<summary><strong>Configuration Options</strong></summary>

```lua
WindowManager.hyper = {"cmd", "alt", "ctrl"}
WindowManager.animationDuration = 0      -- 0 = instant
WindowManager.windowGap = 0              -- Padding in pixels
WindowManager.centerSize = { w = 0.7, h = 0.8 }
WindowManager.sizeIncrement = 0.1
```

</details>

---

### WindowLayouts

Named multi-app window layouts. Each layout positions a set of apps on a
specific monitor with a single hotkey. Add as many layouts as you need.

**Built-in layouts:**

| Shortcut | Layout | Description |
|----------|--------|-------------|
| `Hyper + M` | Ableton + Minimeters | MiniMeters (top 10%) + Ableton Live (bottom 90%) on G27QC (1) |

<details>
<summary><strong>Adding a New Layout</strong></summary>

Add entries to `WindowLayouts.layouts` in `init.lua`:

```lua
WindowLayouts.layouts = {
    MyLayout = {
        hotkey  = "P",                    -- Hyper + P to trigger
        monitor = "Built-in Retina Display",
        apps    = {
            { name = "Code",     position = { x = 0,   y = 0, w = 0.6, h = 1 } },
            { name = "Terminal", position = { x = 0.6, y = 0, w = 0.4, h = 1 } },
        },
    },
}
```

Each app entry supports:
- `name` — Process name (what Hammerspoon sees)
- `launchName` — App name for launching (optional, defaults to `name`)
- `position` — `{ x, y, w, h }` as fractions of the monitor
- `activate` — Bring window to front before positioning (optional)

</details>

---

## Creating New Spoons

1. Create a folder: `Spoons/YourSpoon.spoon/`
2. Add `init.lua` with this template:

```lua
local obj = {}
obj.__index = obj

-- Metadata
obj.name = "YourSpoon"
obj.version = "1.0"
obj.author = "Your Name"

-- Configuration
obj.someOption = "default"

-- Start/Stop lifecycle
function obj:start()
    -- Initialize your spoon
    return self
end

function obj:stop()
    -- Cleanup
    return self
end

return obj
```

3. Load in `init.lua`:
```lua
local YourSpoon = hs.loadSpoon("YourSpoon")
YourSpoon.someOption = "custom"
YourSpoon:start()
```

---

## Utilities

| Shortcut | Action |
|----------|--------|
| `Hyper + R` | Reload configuration |

---

## Troubleshooting

<details>
<summary><strong>Common Issues</strong></summary>

**Windows not moving?**
- Check Accessibility permissions in System Settings
- Reload: `Hyper + R`

**Find monitor name:**
```lua
for _, s in ipairs(hs.screen.allScreens()) do print(s:name()) end
```

**Find app process name:**
```lua
for _, a in ipairs(hs.application.runningApplications()) do print(a:name()) end
```

</details>

---

## License

MIT
