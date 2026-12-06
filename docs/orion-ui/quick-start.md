# Quick start: Roblox Studio

This example uses Roblox Studio's normal client-side ModuleScript workflow.

## 1. Add the library

1. In `ReplicatedStorage`, create a `ModuleScript` named `Orion`.
2. Paste the current contents of [`source`](https://github.com/ologuymmm89yy-arch/Orion/blob/main/source) into it.
3. In `StarterPlayer > StarterPlayerScripts`, create a `LocalScript`.

## 2. Require it from the LocalScript

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OrionLib = require(ReplicatedStorage:WaitForChild("Orion"))

local Window = OrionLib:MakeWindow({
    Name = "My first Orion UI",
    Language = "en",
    SaveConfig = false,
})

local Home = Window:MakeTab({ Name = "Home" })

Home:AddParagraph(
    "Welcome",
    "This interface is running on the client."
)

Home:AddButton({
    Name = "Say hello",
    Callback = function()
        print("Hello from Orion UI")
    end,
})
```

Run the experience in Studio and open **View > Output** to see the button
callback message.

## Keep responsibilities separate

The library renders controls and calls your callbacks. It does not provide
gameplay systems, save data, or server authority. For important game changes,
validate requests on the server using your own RemoteEvents and server code.

## Continue learning

- [Full Orion UI API reference](https://github.com/ologuymmm89yy-arch/Orion/blob/main/Documentation.md)
- [Luau and Roblox video guides](/resources/videos#luau-и-roblox)
- [Roblox Creator Documentation](https://create.roblox.com/docs)
