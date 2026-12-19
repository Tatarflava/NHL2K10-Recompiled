# Picture notes: Xbox 360 look and PS3 look

Why the port's default picture has slightly grey blacks, and what the optional PS3 look changes.

## What the Xbox 360 version does

NHL 2K10 sets the console's output gamma ramp itself. A few frames after start it uploads a 256-entry table whose first entry is 33 out of 1023 instead of 0, and the shadows above it are lifted as well. On the 360 this makes black come out as dark grey (about 8 out of 255) and makes dark background art in the menus, such as the faded team logos and streaks, more visible.

This is how the original looks. We checked it three ways:

- The port with the game's ramp and the Xenia emulator give the same brightness on the same screens (for example 28.2 and 28.2 mean brightness on the Quick Game screen).
- Recordings of real Xbox 360 hardware show the same grey black and the same sparkles on the ice.
- The faded logos behind the team names on the Quick Game screen appear in all three: the port, Xenia and the PS3 version.

## What the PS3 version does

The PS3 version does not apply this ramp. Its picture has true black and, on the screens we measured, is about a quarter darker on average. Converting the port's 360 picture back through the game's ramp gives the PS3 values within about one step, so the difference really is the ramp and not different artwork.

## The PS3 look setting

`patches/ps3_look.patch` adds the setting `gpu.d3d12.ps3_look` to the SDK's Direct3D 12 output. When it is on, the game's ramp is ignored and a fixed curve is uploaded instead:

- black stays 0
- the values 1 to 9 follow the PS3 version's toe
- mid tones are raised by 2 steps, fading to 0 towards white

The curve was fitted against PS3 screenshots of the same screens. It changes only the output ramp: textures, lighting and the ice shader are untouched. On the ice the PS3 version still looks a few percent brighter; this is left as it is for now.

How to switch it on: see "Picture modes" in the [README](../README.md#picture-modes).

## A note on the NHL 2K8 port

NHL 2K8 Recompiled corrects gamma when render targets are resolved. That approach does not fit NHL 2K10: menu scenes that are rendered to a texture (player editor, Create Player, the trophy screen) were corrected twice and came out almost black. This port therefore leaves resolves alone and works only on the final output ramp.
