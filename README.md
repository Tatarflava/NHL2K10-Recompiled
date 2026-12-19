# NHL 2K10 Recompiled

![NHL 2K10 Recompiled](docs/banner.png)

A native Windows port of 2K Sports NHL 2K10 for the Xbox 360, made with static recompilation via the ReXGlue SDK.

> Unofficial fan project. Not affiliated with or endorsed by Take-Two Interactive, 2K Sports, Visual Concepts, Kush Games, the NHL or the NHLPA. All trademarks belong to their owners. This repository contains no game files and no game code. The banner image and screenshots use artwork and logos owned by their respective owners, for identification only. You need your own legally obtained copy of the game. Requests for or links to game files will be removed.

> **Work in progress.** Setup has been tested on the developer's PC, including from a fresh copy of this repository, but nobody else has tried it yet. Expect rough edges.

## What this is

This repository holds the pieces that make the ReXGlue SDK work with NHL 2K10: the project file for the recompiler, a small launcher program and an optional SDK patch for a PS3-like picture. The game itself is translated on your own computer from your own copy.

The recompiler understands NHL 2K10 without any function fixes: the project file lists none.

## Screenshots

Taken from the running port at 1920x1080 (see "Higher resolution" below).

![Title screen](docs/screenshots/01-title-screen.png)

![Main menu](docs/screenshots/02-main-menu.png)

![In game](docs/screenshots/03-in-game.png)

## Status

Works (tested on one PC):
- Boots, menus, the 2K Nav menu
- Quick Game: complete matches, including replays
- Franchise mode: two complete seasons with playoffs, draft, contracts, free agency and the start of the third season, from a build made by `setup.bat` on a fresh copy of this repository
- Sound, music and commentary
- Keyboard and Xbox controller
- The game's own icon on the desktop shortcut

Known issues and things to know:
- Only tested on one PC so far. Reports from other PCs, good or bad, are welcome (see "Reporting problems and test results").
- The bright sparkles on the ice and the slightly grey blacks are how the Xbox 360 version looks, not errors of the port. The PS3 look (see below) gives true black.
- Online modes, achievements and the 2K Share downloads have not been tested.
- The first time the game starts, Windows may ask whether to allow it on public and private networks. The game does not need network access, so you can click Cancel.

## Minimum PC

So far it has been tested on one PC only:

- CPU: AMD Ryzen 7 7800X3D (8 cores)
- Graphics: AMD Radeon RX 7900 XTX
- RAM: 64 GB
- Windows 11, 64-bit

This is a fast PC, so these are not real minimum requirements. You need Windows 10 or 11 (64-bit) and a graphics card that supports Direct3D 12. Building the game uses a lot of memory: setup runs fewer compile jobs on PCs with less RAM, which makes it slower but keeps it working. If you try it on a lower-end PC, please open an issue and say how it went.

## What you need

- Windows 10 or 11, 64-bit, and a graphics card that supports Direct3D 12
- About 15 GB of free disk space for the setup (the finished project folder is about 3 GB), plus room for your extracted game files
- An internet connection for the first setup (it downloads the ReXGlue SDK and its libraries)
- Your own copy of NHL 2K10 for Xbox 360 (Title ID 54540853, version 1), extracted so that `default.xex` and the game's other files sit in one folder. Extract your game's disc image with a tool such as Xbox Image Browser. The supported `default.xex` is 26,718,208 bytes with the SHA-256 hash `1931ED5A4CDD2BB5A1F106122621EB58D978117AEC291FE1B531FBC3FADFAF73`. Other releases are not supported, and setup warns you if yours is different.
- Visual Studio 2022 (Community or the free Build Tools) with these parts ticked in the Visual Studio Installer: "Desktop development with C++", "C++ Clang Compiler for Windows" and "C++ CMake tools for Windows". Instead of the Clang part, LLVM from llvm.org installed to its default folder also works.
- Git for Windows

## Setup

1. Install the tools listed above.
2. Download this project into a short folder path (long paths can break the build). Open a command prompt and run:

        git clone https://github.com/Tatarflava/NHL2K10-Recompiled.git C:\NHL2K10

3. Open the `C:\NHL2K10` folder and double-click `setup.bat`. When it asks, type the path to your extracted game folder (the folder that contains `default.xex`) and press Enter. Or start it from a command prompt with the folder: `setup.bat -GameDataRoot "D:\path\to\your\extracted\game"`.
4. Wait. Setup checks your tools and game files, downloads the ReXGlue SDK v0.15.0 with its libraries, applies the patch from `patches\`, translates `default.xex` into C++ code, builds everything and creates a desktop shortcut. On the developer's PC the first run took 6 to 7 minutes, including the downloads. Slower PCs or connections will take longer, possibly 30 minutes or more.
5. Start the game with the "NHL 2K10 Recompiled" shortcut on your desktop, or run `dist\Launch NHL 2K10.bat`. `dist\Launch NHL 2K10 (PS3 look).bat` starts it with the PS3 look.

Notes:

- If setup stops, it prints what went wrong. Fix the problem and run `setup.bat` again; finished steps are skipped. Detailed logs are in `.local\logs`.
- Setup remembers the game folder, so later runs need no arguments.
- Options: `-Rebuild` builds everything again from scratch, `-ValidateOnly` only runs the checks, `-NoShortcut` skips the desktop shortcut, `-Jobs N` sets the number of parallel compile jobs (default: based on your RAM).
- The game's icon is read from your own copy of the game (your `default.xex`) during setup. The icon is not part of this repository.
- Setup never changes your game folder. It creates a folder named `assets` inside the project that is a link to your game folder, not a copy, and only reads from it. Before deleting the project folder by hand, open a command prompt in it and run `rmdir assets`, so your game files are not touched.
- Saves are stored in `dist\user` inside the project folder. Back this folder up before trying new builds.

### Updating

Run `git pull` in the project folder, then `setup.bat`. Your saves in `dist\user` are not touched.

## Picture: Xbox 360 look and PS3 look

By default the game looks as it does on the Xbox 360, including the game's own gamma table with slightly lifted blacks. Setup applies `patches/ps3_look.patch` to the SDK, which adds the setting `gpu.d3d12.ps3_look`. It replaces that table with a curve fitted to the PS3 version: true black and slightly brighter mid tones. Switch it on with `dist\Launch NHL 2K10 (PS3 look).bat`, with `--gpu.d3d12.ps3_look=true` on the command line, or in the settings file `nhl2k10.toml` next to `nhl2k10.exe` in the `dist` folder (create it if it is missing):

```toml
[gpu.d3d12]
ps3_look = true
```

It can also be switched while the game runs in the F4 settings overlay.

## Higher resolution

The game renders at 720p by default. To render at a higher resolution, close the game, right-click the "NHL 2K10 Recompiled" shortcut, choose Properties, and add ` --resolution_scale_x=2 --resolution_scale_y=2` to the end of the Target box (2 gives 1440p, 3 gives 4K). This needs a stronger graphics card. The screenshots above were taken this way.

The game starts in a borderless full-screen window. For a normal window, add ` --fullscreen=false --window_width=1920 --window_height=1080` (or any other size).

## Reporting problems and test results

Found a bug, or hit a problem during setup? Please [open an issue](https://github.com/Tatarflava/NHL2K10-Recompiled/issues/new/choose). Test reports are just as welcome as bug reports, including "it worked": this project has only been tested on one PC, so every report helps. Useful things to include are your Windows version, your CPU, graphics card and RAM, whether setup finished, and the last lines of the logs in `.local\logs` inside the project folder.

Please do not post or link game files. Requests for game files will be removed.

## Controls (keyboard)

Keyboard mode is on in the launcher (`--mnk_mode=true`). Defaults:
- Start: Enter
- A: Space  B: Backspace  X: L  Y: P
- Left stick (skate): W A S D   Right stick (pro stick): arrow keys
- Triggers: Q / E
- F4 shows the settings overlay

An Xbox controller also works.

## How this was made

This project was developed with Claude Code, an AI coding tool by Anthropic, working on the project owner's PC. Claude wrote the analysis tools, code and patches; the project owner tested on the game, compared it with the PS3 and Xbox 360 versions, and made all decisions. It has been tested on one PC. The code has not been reviewed by anyone else.

## Credits

- 2K Sports, Visual Concepts and Kush Games for the original game
- The ReXGlue SDK by Tom Clay and contributors
- The Xenia project (Ben Vanik and contributors), whose work the SDK's graphics code builds on
- NHL 2K8 Recompiled by anishchandra24, whose project showed the way for this one
- Claude (Anthropic): AI coding tool used to write code, patches and diagnostics (see "How this was made")

## License

The files in this repository are released under the GNU General Public License v3.0 (see LICENSE). The license covers only what this project is entitled to license. It grants no rights to the game's files, or to anything generated from them on your own computer. The banner image and the screenshots show artwork and logos owned by their respective owners and are not covered by this license. The SDK patch modifies code from the ReXGlue SDK and Xenia, which keep their own BSD licenses (see THIRD_PARTY_NOTICES.md).
