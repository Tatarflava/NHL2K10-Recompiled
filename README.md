# NHL 2K10 Recompiled

![NHL 2K10 Recompiled](docs/banner.png)

NHL 2K10 (Xbox 360, 2009) running natively on Windows. The game's PowerPC code is translated to C++ with the [ReXGlue SDK](https://github.com/rexglue/rexglue-sdk) and built into a normal Windows program, on your PC and from your own copy of the game.

> [!IMPORTANT]
> This is a fan project with no connection to Take-Two Interactive, 2K Sports, Visual Concepts, Kush Games, the NHL or the NHLPA, and none of them endorse it. Trademarks are the property of their owners. Nothing from the game is included here: no game files and no game code. To play you need an Xbox 360 copy of NHL 2K10 that you own. Banner and screenshots show the owners' artwork and logos only to identify the game. Issues that ask for or link to game files get deleted.

> [!WARNING]
> Early release. Setup and the game have been tested on two PCs, one of them without any of the build tools installed before. There are no reports from other users yet.

## Just want to play?

1. Extract your NHL 2K10 disc image so that `default.xex` sits in a folder with the other game files.
2. Download `NHL2K10-Recompiled-Setup.exe` from [Releases](https://github.com/Tatarflava/NHL2K10-Recompiled/releases), pick that folder, click Install.
3. Wait for the build (10 to 30 minutes), then click Play.

Details, requirements and the manual route are under [Installing](#installing).

## Features

- **No function fixes needed.** ReXGlue v0.15.0 translates the whole game without a single hand-written function boundary or jump table entry. The project file `nhl2k10_manifest.toml` lists none.
- **Xbox 360 look or PS3 look.** By default the picture matches the Xbox 360, including the game's own gamma table. An optional SDK patch replaces that table with a curve fitted to screenshots of the PS3 version (true black, slightly brighter mid tones). See [Picture modes](#picture-modes).
- **Long-run tested.** Franchise mode ran six full simulated seasons (2009-10 to 2014-15) with playoffs, draft, contracts and free agency, into the seventh, in one session. Memory use stayed flat at about 1 GB.
- Quick Game with replays, the 2K Nav menu, sound, music and commentary.
- Keyboard or Xbox controller.
- Render scale up to 4K, borderless full screen or a window.
- The desktop shortcut gets the game's icon, read from your own `default.xex`.

## Screenshots

From the running port at 1920x1080.

![Title screen](docs/screenshots/title.png)

![Main menu](docs/screenshots/main-menu.png)

![In game](docs/screenshots/in-game.png)

## Known issues

- Tested on two PCs only, both with AMD processors and graphics cards. Please report how it runs on yours, good or bad.
- Online modes, achievements and 2K Share downloads are untested.
- On first start Windows may ask whether the game may use public and private networks. It does not need network access; Cancel is fine.

## FAQ

**The blacks look slightly grey and the ice sparkles. Is that a bug?**
No. The Xbox 360 version looks like this: the game ships its own gamma table with lifted shadows, and the sparkles are part of the ice shader. We compared the port with the Xenia emulator, with recordings of real Xbox 360 hardware and with the PS3 version. If you prefer deep blacks, use the PS3 look. Measurements and details: [docs/PICTURE.md](docs/PICTURE.md).

**Why the Xbox 360 version and not the PS3 version?**
The ReXGlue SDK translates Xbox 360 programs (PowerPC code in an XEX file). The PS3 version uses a different processor setup and is not supported.

**Does it change my game files?**
No. Setup only reads from your game folder.

**Where are my saves?**
In `dist\user` inside the install folder. Back it up before trying new builds.

## Requirements

- Windows 10 or 11, 64-bit, and a graphics card with Direct3D 12
- About 15 GB free for the build (the finished folder is about 3 GB), plus your extracted game
- Internet for the first setup (it downloads the ReXGlue SDK and its libraries)
- NHL 2K10 for Xbox 360 (Title ID 54540853, version 1), extracted with a tool such as Xbox Image Browser. Supported is the `default.xex` with 26,718,208 bytes and SHA-256 `1931ED5A4CDD2BB5A1F106122621EB58D978117AEC291FE1B531FBC3FADFAF73`. Setup warns you if yours differs; other releases are not supported.
- Visual Studio 2022 (Community or the free Build Tools) with "Desktop development with C++" and "C++ CMake tools for Windows"
- LLVM 22 or newer in its default folder (`winget install --id LLVM.LLVM -e`). The Clang that Visual Studio 2022 offers is version 19, which is too old for the SDK.
- Git for Windows
- Python 3 is used if present; otherwise setup downloads a portable copy into the project folder

Tested so far, both on Windows 11: Ryzen 7 7800X3D, Radeon RX 7900 XTX, 64 GB RAM and Ryzen 7 5800X, Radeon RX 6750 XT, 32 GB RAM (Quick Game at 60 FPS in 1080p). Both are fast PCs, so this is no minimum. Compiling needs a lot of memory; setup starts fewer compile jobs on PCs with less RAM, which is slower but works. Reports from weaker PCs are very welcome.

## Installing

### Setup program

1. Get `NHL2K10-Recompiled-Setup.exe` from the [Releases page](https://github.com/Tatarflava/NHL2K10-Recompiled/releases). Compare its SHA-256 with the one in the release notes if you like.
2. Start it. The program is not code-signed, so Windows SmartScreen may warn: "More info", then "Run anyway". Smart App Control on Windows 11 can block it completely; in that case use the manual route below.
3. Choose your game folder (the one with `default.xex`) and a short install folder, then Install.
4. Missing Git, LLVM or Visual Studio 2022 are installed through winget (Windows asks for permission). Then the project is downloaded and built. Allow 10 to 30 minutes plus downloads.
5. Click Play or use the desktop shortcut "NHL 2K10 Recompiled". "Use the PS3 look" starts with the PS3 look.

Some antivirus programs distrust new unsigned installers that start PowerShell, Git and winget. The full source is in [`installer`](installer); `installer\build-installer.ps1` builds it with the C# compiler included in Windows. The manual route does not use it at all.

Tested with all tools already present, and on a PC that had none of them: installing Git, LLVM and Visual Studio took about 15 minutes there, download and build about 9.

### Manual (from source)

1. Install the tools from [Requirements](#requirements).
2. Clone into a short path (long paths can break the build):

        git clone https://github.com/Tatarflava/NHL2K10-Recompiled.git C:\NHL2K10

3. Run `setup.bat` in that folder and enter your game folder when asked, or pass it directly: `setup.bat -GameDataRoot "D:\path\to\your\extracted\game"`.
4. Setup checks tools and game files, fetches ReXGlue SDK v0.15.0, applies `patches\ps3_look.patch`, builds the SDK, generates C++ from your `default.xex`, compiles it and creates the shortcut. First run here: 6 to 7 minutes including downloads; slower PCs may need 30 minutes or more.
5. Start with the shortcut, `dist\Launch NHL 2K10.bat` or `dist\Launch NHL 2K10 (PS3 look).bat`.

Setup options: `-Rebuild` (everything from scratch), `-ValidateOnly` (checks only), `-NoShortcut`, `-Jobs N` (parallel compile jobs, default depends on RAM). The game folder is remembered. If a step fails, setup says why; fix it and run `setup.bat` again, finished steps are skipped. Logs: `.local\logs`.

Setup links your game folder into the project as `assets` (a link, not a copy). If you delete the project folder by hand, run `rmdir assets` in it first so the link is removed and your game files stay untouched.

### Updating and uninstalling

Update: run the setup program again with the same install folder, or `git pull` and `setup.bat` for a manual install. Saves in `dist\user` are kept.

Uninstall: Settings, Apps, "NHL 2K10 Recompiled", or "Uninstall" in the setup program. Your game files are never touched; you choose whether saves are deleted or moved to Documents.

## Settings

### Picture modes

![Xbox 360 look and PS3 look, same screen](docs/screenshots/picture-modes.png)

| Mode | Blacks | Start with |
|---|---|---|
| Xbox 360 look (default) | as on the 360, slightly lifted | `dist\Launch NHL 2K10.bat` |
| PS3 look | true black, mid tones a bit brighter | `dist\Launch NHL 2K10 (PS3 look).bat` or `--gpu.d3d12.ps3_look=true` |

The PS3 look is the setting `gpu.d3d12.ps3_look` added by `patches/ps3_look.patch`. To keep it on, put this in `dist\nhl2k10.toml` (create the file if needed):

```toml
[gpu.d3d12]
ps3_look = true
```

It can also be toggled in the F4 overlay while playing.

How the curve was made and why the default stays at the 360 look: [docs/PICTURE.md](docs/PICTURE.md).

### Resolution and window

The game renders at 720p. For more, add ` --resolution_scale_x=2 --resolution_scale_y=2` to the Target box in the shortcut's Properties (2 = 1440p, 3 = 4K; needs a stronger graphics card). The screenshots above use this.

Default is a borderless full-screen window. For a normal window add ` --fullscreen=false --window_width=1920 --window_height=1080`.

## Controls

The launcher turns keyboard mode on (`--mnk_mode=true`). An Xbox controller works as well.

| Controller | Keyboard |
|---|---|
| Start | Enter |
| A / B / X / Y | Space / Backspace / L / P |
| Left stick (skating) | W A S D |
| Right stick (pro stick) | Arrow keys |
| Left / right trigger | Q / E |
| Settings overlay | F4 |

## How it works

```
your default.xex ──► ReXGlue codegen ──► generated C++ ──► clang build ──► nhl2k10.exe
                       (nhl2k10_manifest.toml)              (+ src/, SDK runtime)
```

| Path | Content |
|---|---|
| `nhl2k10_manifest.toml` | Project file for the recompiler (no function fixes) |
| `src/` | Launcher and hooks |
| `patches/ps3_look.patch` | Optional PS3-look setting for the SDK's Direct3D 12 output |
| `scripts/setup.ps1`, `setup.bat` | Checks, SDK download and patch, code generation, build, shortcut |
| `installer/` | Source of the setup program |
| `.github/ISSUE_TEMPLATE/` | Forms for bug and test reports |

Generated code, the SDK and anything from the game stay on your PC and are never part of this repository.

## Reporting problems and test results

[Open an issue](https://github.com/Tatarflava/NHL2K10-Recompiled/issues/new/choose) for bugs, setup problems, or simply "it works on my PC". Helpful: Windows version, CPU, graphics card, RAM, whether setup finished, and the end of the logs (`%TEMP%\NHL2K10-Setup.log` for the setup program, `.local\logs` in the project folder for the setup steps). Do not post or link game files.

## Development and AI usage

NHL 2K10 Recompiled is a project by Tatarflava, who started it, chose the approach and the tools, and directed the work from the first build to this release:

- **Ideas and direction:** porting NHL 2K10 with ReXGlue, and many of the ideas for tracking down problems, such as logging what the game reads and writes, tracing which game functions get called, recording controller input to work out the 2K Nav menu, and listening through the game's audio.
- **Testing:** every build was played and checked on the game, from the first boot to six simulated franchise seasons in a row.
- **Comparison work:** screen-by-screen comparisons with the PS3 version and the Xbox 360 (Xenia and recordings of real hardware) separated the original game's behaviour from errors of the port and led to the PS3 look.
- **Knowledge base:** a project knowledge base, built up alongside the port, carried every finding about the game and the port from one working session to the next.
- **Decisions:** what goes into the release and what stays out.

Code, patches and analysis tools were written with Claude Code (Anthropic) as the coding tool, based on these ideas and test results. Nobody else has reviewed the code so far.

## Credits

| Who | For |
|---|---|
| Tatarflava | Project, analysis ideas, testing, comparison work, decisions |
| 2K Sports, Visual Concepts, Kush Games | The original game |
| Tom Clay and contributors | ReXGlue SDK |
| Ben Vanik and the Xenia contributors | Xenia, on which the SDK's graphics code builds |
| anishchandra24, [NHL 2K8 Recompiled](https://github.com/anishchandra24/NHL2K8-Recompiled) | The first NHL 2K port on ReXGlue; the setup program and parts of the setup script are based on that project (GPL-3.0) |
| Claude Code (Anthropic) | Coding tool for code, patches and diagnostics (see Development and AI usage) |

## License

GNU General Public License v3.0, see [LICENSE](LICENSE). It covers only what this project may license: no rights to the game's files or to anything generated from them on your PC. Banner and screenshots show artwork and logos of their owners and are excluded. The SDK patch changes code from the ReXGlue SDK and Xenia, which keep their BSD licenses (see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
