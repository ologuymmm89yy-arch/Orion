# Orion UI

Orion UI is a Luau interface library for Roblox experiences. It creates
client-side windows, tabs, controls, notifications, themes, and utility
widgets. The API reference and library source live in the
[Orion GitHub repository](https://github.com/ologuymmm89yy-arch/Orion).

## What it provides

- windows, tabs, sections, and searchable controls;
- buttons, toggles, sliders, dropdowns, textboxes, keybinds, and color pickers;
- themes, notifications, icons, and optional media controls;
- touch-friendly layouts and a performance mode;
- configuration flags, runtime modules, and small Luau utilities;
- an optional code-editor widget that edits text only—it does not execute it.

The library is a UI layer, not a game backend. Game state, persistence,
permissions, and server-side validation belong in the experience's own code.

## Start here

Follow the [quick start](/orion-ui/quick-start) to add the ModuleScript in
Roblox Studio. For the full current API, see
[`Documentation.md` on GitHub](https://github.com/ologuymmm89yy-arch/Orion/blob/main/Documentation.md).

## Learn Luau

The [video guide catalog](/resources/videos#luau-и-roblox) includes community
introductions to Luau and Roblox scripting. They teach the language and Studio
basics; they are not Orion UI tutorials.

<VideoPlaceholder
  title="All Of Roblox Lua (Luau) in 21 Minutes"
  video-id="LWL5QUdSQiA"
/>

## Compatibility and safety

Orion UI is designed to run in a client context such as a `LocalScript`.
HTTP-based loading is optional and depends on the host explicitly supporting
the required APIs; Roblox Studio's normal workflow is a `ModuleScript` and
`require`.

The library does not include executor-specific protection or bypass code.
Do not use it to bypass Roblox security, game rules, or moderation systems.
