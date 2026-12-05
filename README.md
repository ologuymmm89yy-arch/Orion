# Orion

Orion is a single repository for two projects:

- **Orion UI** — a configurable Roblox Luau interface library;
- **OrionOS** — an experimental Arch Linux live desktop and installer for PC gaming.

## Repository layout

| Path | Purpose |
| --- | --- |
| `source` | Orion UI Luau ModuleScript |
| `Documentation.md` | Orion UI API reference |
| `Examples/` | Orion UI usage examples |
| `distro/` | OrionOS archiso profile and recovery tools |
| `docs/` | VitePress website for Arch Linux and OrionOS documentation |
| `DIFFERENCES.md` | Differences from the original Orion project |

## Orion UI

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

See [Documentation.md](Documentation.md) for the complete UI API and the
[documentation website](docs/README.md) for Arch Linux and OrionOS.

## OrionOS

OrionOS is an Arch Linux-based live environment with:

- KDE Plasma and SDDM;
- Steam, Lutris, Heroic, Wine, Proton compatibility tools and Gamescope;
- NVIDIA/AMD/Intel graphics packages;
- PowerShell 7;
- game compatibility checks;
- hardware diagnostics and memory protection;
- boot, snapshot, disk and file recovery tools.

Build instructions: [distro/README.md](distro/README.md).

The experimental VirtualBox preview is published at:
<https://github.com/ologuymmm89yy-arch/Orion/releases/tag/v0.1.0-orionos-vbox>

## Development status

Orion UI is usable in Roblox Studio under the compatibility rules documented
in the repository. OrionOS is an experimental preview and must be tested in a
virtual machine before installation on physical hardware.
