# WindowManager.spoon

VIM-style window management with instant snapping. Replaces tools like Rectangle Pro.

## Features

- **Halves** — Split windows left/right/top/bottom
- **Quarters** — Snap to any corner
- **Thirds** — Left, center, right third (and two-thirds)
- **Sizing** — Maximize, center, grow/shrink incrementally
- **Multi-monitor** — Move windows between screens

## Keyboard Shortcuts

All shortcuts use **Hyper** = `Cmd + Alt + Ctrl` (configurable).

### Halves (VIM-style HJKL)
| Key | Action |
|-----|--------|
| `H` | Left half |
| `L` | Right half |
| `K` | Top half |
| `J` | Bottom half |

### Quarters
| Key | Action |
|-----|--------|
| `Y` | Top-left |
| `U` | Top-right |
| `B` | Bottom-left |
| `N` | Bottom-right |

### Thirds
| Key | Action |
|-----|--------|
| `D` | Left third |
| `F` | Center third |
| `G` | Right third |
| `E` | Left two-thirds |
| `T` | Right two-thirds |

### Sizing & Screens
| Key | Action |
|-----|--------|
| `Return` | Maximize |
| `C` | Center (70×80%) |
| `-` | Shrink by 10% |
| `=` | Grow by 10% |
| `[` | Move to left screen |
| `]` | Move to right screen |
| `O` | Move to next screen |

## Configuration

```lua
local WindowManager = hs.loadSpoon("WindowManager")

WindowManager.hyper             = {"cmd", "alt", "ctrl"}
WindowManager.animationDuration = 0          -- 0 = instant
WindowManager.windowGap         = 0          -- Padding in pixels
WindowManager.centerSize        = { w = 0.7, h = 0.8 }
WindowManager.sizeIncrement     = 0.1        -- Grow/shrink step

-- Override any key (only the ones you set are changed)
WindowManager.keys = {
    leftHalf  = "H",
    rightHalf = "L",
    -- ...
}

WindowManager:start()
```

## API

| Method | Description |
|--------|-------------|
| `moveWindow(x, y, w, h)` | Position focused window (0–1 fractions of screen) |
| `moveToScreen(direction)` | Move window: `"west"`, `"east"`, or `"next"` |
| `resizeWindow(delta)` | Resize by fraction (positive = grow, negative = shrink) |
| `start()` | Bind all hotkeys |
| `stop()` | Unbind all hotkeys |
