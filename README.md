# NHL 2K10 Recompiled

A native Windows port of 2K Sports NHL 2K10 for the Xbox 360, made with static recompilation via the ReXGlue SDK.

> Unofficial fan project. Not affiliated with or endorsed by Take-Two Interactive, 2K Sports, Visual Concepts, Kush Games, the NHL or the NHLPA. All trademarks belong to their owners. This repository contains no game files and no game code. You need your own legally obtained copy of the game. Requests for or links to game files will be removed.

> **Work in progress.** Setup works on the developer's PC and has been tested from a fresh copy of this repository, but nobody else has tried it yet. Expect rough edges.

![Quick Game, Pittsburgh at Detroit, running natively on Windows](docs/screenshot-gameplay.jpg)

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
- Visual Studio 2022 (the free Build Tools are enough) with "Desktop development with C++", "C++ Clang Compiler for Windows" and "C++ CMake tools for Windows". Instead of the Clang component, LLVM from llvm.org installed to its default folder also works.
- Git for Windows

## Setup

1. Download or clone this repository to a short path, for example `C:\NHL2K10`.
2. Run `setup.bat`, or from a command prompt: `setup.bat -GameDataRoot "D:\path\to\your\extracted\game"`.
   Setup remembers the game folder, so later runs need no arguments.
3. Setup checks your PC and the game files, downloads the ReXGlue SDK v0.15.0 with its libraries, applies the patch from `patches\`, translates `default.xex` into C++ code and builds everything. The first run takes about 10 to 30 minutes, depending on your PC and internet connection. On the developer's PC it took 7 minutes.
4. Start the game with the desktop shortcut "NHL 2K10 Recompiled" or `dist\Launch NHL 2K10.bat`. `dist\Launch NHL 2K10 (PS3 look).bat` starts it with the PS3 look.

Options: `-Rebuild` builds everything again from scratch, `-ValidateOnly` only runs the checks, `-NoShortcut` skips the desktop shortcut, `-Jobs N` sets the number of parallel compile jobs (default: based on your RAM).

Setup never changes your game folder. It links it into the project as `assets` and only reads from it. Logs are in `.local\logs`.

The first time the game starts, Windows may ask whether to allow it on public and private networks. The game does not need network access, so you can click Cancel.

Controls: an Xbox controller works. On the keyboard: Enter = Start, Space = A, Backspace = B, L = X, P = Y, WASD = move, arrow keys = pro stick, Q/E = triggers. F4 opens the settings overlay.

## Picture: Xbox 360 look and PS3 look

By default the game looks as it does on the Xbox 360, including the game's own gamma table with slightly lifted blacks. Setup applies `patches/ps3_look.patch` to the SDK, which adds the setting `gpu.d3d12.ps3_look`. It replaces that table with a curve fitted to the PS3 version: true black and slightly brighter mid tones. Switch it on with `--gpu.d3d12.ps3_look=true` on the command line, or in `nhl2k10.toml`:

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
