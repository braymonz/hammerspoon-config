--[[
================================================================================
  HAMMERSPOON CONFIGURATION
================================================================================

  This is the main configuration file for Hammerspoon.
  
  All window management is handled by Spoons (modular plugins).
  Edit the configuration below to customize behavior.
  
  QUICK REFERENCE (Hyper = Shift + Ctrl + Alt + Cmd):
  ---------------------------------------------------
  HALVES:   H/J/K/L (left/down/up/right)
  QUARTERS: Y/U/B/N (top-left/top-right/bottom-left/bottom-right)
  THIRDS:   D/F/G (left/center/right), E/T (left 2/3, right 2/3)
  
  SIZING:   Return (maximize), C (center), - (smaller), = (larger)
  SCREENS:  [ (left screen), ] (right screen), O (next screen)
  
  LAYOUTS:  M (Ableton layout)
  UTILITY:  R (reload config)

================================================================================
]]

-- Enables the hs command-line tool
require('hs.ipc')

-- ============================================================================
-- CONFIGURATION
-- ============================================================================

local config = {
    -- Modifier key combination (Hyper key)
    hyper = {"cmd", "alt", "ctrl", "shift"},
    
    -- Window animation (0 = instant)
    animationDuration = 0,
    
    -- Gap around windows (pixels)
    windowGap = 0,
    
    -- Center window size (percentage)
    centerSize = { w = 0.7, h = 0.8 },
    
    -- Grow/shrink increment
    sizeIncrement = 0.1,
    
    -- Music production monitor
    studioMonitor = "G27QC (1)",
    
    -- Music apps
    musicApps = {
        miniMeters = "MiniMeters",
        daw = "Ableton Live 12 Suite",
        dawProcess = "Live",  -- How it appears in running apps
    },
    
    -- MiniMeters height (percentage)
    miniMetersHeight = 0.10,
}

-- ============================================================================
-- KEYBINDINGS
-- ============================================================================

local keys = {
    -- Halves (VIM-style)
    leftHalf     = "H",
    rightHalf    = "L",
    topHalf      = "K",
    bottomHalf   = "J",
    
    -- Quarters
    topLeft      = "Y",
    topRight     = "U",
    bottomLeft   = "B",
    bottomRight  = "N",
    
    -- Thirds
    leftThird    = "D",
    centerThird  = "F",
    rightThird   = "G",
    leftTwoThirds  = "E",
    rightTwoThirds = "T",
    
    -- Sizing
    maximize     = "Return",
    center       = "C",
    smaller      = "-",
    larger       = "=",
    
    -- Screen movement
    leftScreen   = "[",
    rightScreen  = "]",
    nextScreen   = "O",
    
    -- Special
    abletonLayout = "M",
    reload       = "R",
}

-- ============================================================================
-- LOAD AND CONFIGURE SPOONS
-- ============================================================================

-- WindowManager Spoon
local WindowManager = hs.loadSpoon("WindowManager")
WindowManager.hyper = config.hyper
WindowManager.animationDuration = config.animationDuration
WindowManager.windowGap = config.windowGap
WindowManager.centerSize = config.centerSize
WindowManager.sizeIncrement = config.sizeIncrement
WindowManager.keys = keys
WindowManager:start()

-- WindowLayouts Spoon
local WindowLayouts = hs.loadSpoon("WindowLayouts")
WindowLayouts.hyper = config.hyper
WindowLayouts.layouts = {
    -- Ableton + MiniMeters on studio monitor
    Ableton = {
        hotkey  = keys.abletonLayout,
        monitor = config.studioMonitor,
        apps    = {
            {
                name       = config.musicApps.dawProcess,
                launchName = config.musicApps.daw,
                position   = { x = 0, y = config.miniMetersHeight, w = 1, h = 1 - config.miniMetersHeight },
            },
            {
                name       = config.musicApps.miniMeters,
                launchName = config.musicApps.miniMeters,
                position   = { x = 0, y = 0, w = 1, h = config.miniMetersHeight },
                activate   = true,
            },
        },
    },

    -- Add more layouts here:
    -- Coding = {
    --     hotkey  = "P",
    --     monitor = "Built-in Retina Display",
    --     apps    = {
    --         { name = "Code", position = { x = 0, y = 0, w = 0.6, h = 1 } },
    --         { name = "Terminal", position = { x = 0.6, y = 0, w = 0.4, h = 1 } },
    --     },
    -- },
}
WindowLayouts:start()

-- ============================================================================
-- RELOAD HOTKEY
-- ============================================================================

hs.hotkey.bind(config.hyper, keys.reload, function()
    hs.reload()
end)

-- ============================================================================
-- STARTUP
-- ============================================================================

hs.alert.show("Hammerspoon loaded", 1)
