# NHL 2K10 Recompiled

A native Windows port of 2K Sports NHL 2K10 for the Xbox 360, made with static recompilation via the ReXGlue SDK.

> Unofficial fan project. Not affiliated with or endorsed by Take-Two Interactive, 2K Sports, Visual Concepts, Kush Games, the NHL or the NHLPA. All trademarks belong to their owners. This repository contains no game files and no game code. You need your own legally obtained copy of the game. Requests for or links to game files will be removed.

> **Work in progress.** There is no setup script yet. This repository is not ready for players.

## What this is

This repository holds the pieces that make the ReXGlue SDK work with NHL 2K10: the project file for the recompiler, a small launcher program and an optional SDK patch for a PS3-like picture. The game itself is translated on your own computer from your own copy.

The recompiler understands NHL 2K10 without any function fixes: the project file lists none.

## Status

Tested on one PC:
- Quick Game, complete matches with replays
- Franchise mode: a full season with playoffs, draft, contracts, free agency and the start of the next season
- Sound, music and commentary
- Keyboard and Xbox controller

## What you need

- Your own copy of NHL 2K10 for Xbox 360 (Title ID 54540853, version 1), extracted so that `default.xex` and the game's other files sit in one folder. The supported `default.xex` is 26,718,208 bytes with the SHA-256 hash `1931ED5A4CDD2BB5A1F106122621EB58D978117AEC291FE1B531FBC3FADFAF73`. Other releases are not supported.
- Visual Studio 2022 with "Desktop development with C++", "C++ Clang Compiler for Windows" and "C++ CMake tools for Windows"
- Git for Windows

## Picture: Xbox 360 look and PS3 look

By default the game looks as it does on the Xbox 360, including the game's own gamma table with slightly lifted blacks. With `patches/ps3_look.patch` applied to the SDK, the setting `gpu.d3d12.ps3_look` replaces that table with a curve fitted to the PS3 version: true black and slightly brighter mid tones. Switch it on with `--gpu.d3d12.ps3_look=true` on the command line, or in `nhl2k10.toml`:

```toml
[gpu.d3d12]
ps3_look = true
```

It can also be switched while the game runs in the settings overlay.

## How this was made

This project was developed with Claude Code, an AI coding tool by Anthropic, working on the project owner's PC. Claude wrote the analysis tools, code and patches; the project owner tested on the game, compared it with the PS3 and Xbox 360 versions, and made all decisions. The code has not been reviewed by anyone else.

## Credits

- 2K Sports, Visual Concepts and Kush Games for the original game
- The ReXGlue SDK by Tom Clay and contributors
- The Xenia project (Ben Vanik and contributors), whose work the SDK's graphics code builds on
- NHL 2K8 Recompiled by anishchandra24, whose project showed the way for this one

## License

The files in this repository are released under the GNU General Public License v3.0 (see LICENSE). The license covers only what this project is entitled to license. It grants no rights to the game's files, or to anything generated from them on your own computer. The SDK patch modifies code from the ReXGlue SDK and Xenia, which keep their own BSD licenses (see THIRD_PARTY_NOTICES.md).
