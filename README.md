# Orion UI

Orion UI is a configurable Luau interface library for Roblox experiences.

## Repository layout

| Path | Purpose |
| --- | --- |
| `source` | Orion UI ModuleScript |
| `Documentation.md` | Full API reference |
| `Examples/` | Usage examples |
| `docs/` | Markdown documentation index |
| `DIFFERENCES.md` | Differences from the original Orion project |

## Quick start

Create an Orion `ModuleScript` in Roblox Studio and load it from a
`LocalScript`:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OrionLib = require(ReplicatedStorage:WaitForChild("Orion"))

local Window = OrionLib:MakeWindow({
    Name = "My project",
    Theme = "Glass",
    Language = "en",
    SaveConfig = false,
})

local Tools = Window:MakeTab({ Name = "Tools" })
Tools:AddButton({
    Name = "Run",
    Callback = function()
        print("Ready")
    end,
})
```

See [Documentation.md](Documentation.md) for the complete API and
[docs/README.md](docs/README.md) for the documentation index.
