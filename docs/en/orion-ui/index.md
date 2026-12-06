# Orion UI

Orion UI is a Luau interface library for Roblox experiences. It provides
client-side windows, tabs, controls, notifications, themes, and utility
widgets. The API reference and source are available in the
[Orion GitHub repository](https://github.com/ologuymmm89yy-arch/Orion).

## Features

- windows, tabs, sections, and searchable controls;
- buttons, toggles, sliders, dropdowns, textboxes, keybinds, and color pickers;
- themes, notifications, icons, and optional media controls;
- touch-friendly layouts and a performance mode;
- configuration flags, runtime modules, and small Luau utilities;
- an optional code-editor widget for editing text only—it does not execute it.

Orion UI is a presentation layer, not a game backend. The experience must
provide its own game state, persistence, permissions, and server-side
validation.

## Get started

Follow the [quick start](/en/orion-ui/quick-start) to add the ModuleScript in
Roblox Studio. For the full current API, see
[`Documentation.md` on GitHub](https://github.com/ologuymmm89yy-arch/Orion/blob/main/Documentation.md).

## Learn Luau

The [video guide catalog](/en/resources/videos#luau-and-roblox) includes
community introductions to Luau and Roblox scripting. These teach language
and Studio basics; they are not Orion UI tutorials.

<VideoPlaceholder
  title="All Of Roblox Lua (Luau) in 21 Minutes"
  video-id="LWL5QUdSQiA"
/>

## Compatibility and safety

Orion UI is designed to run in a client context such as a `LocalScript`.
HTTP-based loading is optional and depends on the host explicitly supporting
the required APIs; the normal Roblox Studio workflow uses a `ModuleScript`
and `require`.

The library does not include executor-specific protection or bypass code.
Do not use it to bypass Roblox security, game rules, or moderation systems.
