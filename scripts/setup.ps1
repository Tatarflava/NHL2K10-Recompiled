# NHL 2K10 Recompiled - setup script: checks, SDK download and patch, code generation, build.
# Structure and parts of the checks follow scripts/setup.ps1 of NHL 2K8 Recompiled by anishchandra24
# (https://github.com/anishchandra24/NHL2K8-Recompiled, GPL-3.0).
# Usage: setup.bat -GameDataRoot "D:\path\to\extracted\game"
#        (or powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -GameDataRoot ...)
param(
    [string]$GameDataRoot = "",
    [switch]$ValidateOnly,
    [switch]$Rebuild,
    [switch]$NoShortcut,
    [int]$Jobs = 0
)

$ExpectedSha256 = "1931ED5A4CDD2BB5A1F106122621EB58D978117AEC291FE1B531FBC3FADFAF73"
$ExpectedSize   = 26718208
$SdkRepo   = "https://github.com/rexglue/rexglue-sdk"
$SdkTag    = "v0.15.0"
$SdkCommit = "0a5135fadf3befbf7782a7417cef68c730c5b443"
$RepoRoot  = Split-Path -Parent $PSScriptRoot
$LocalDir  = Join-Path $RepoRoot ".local"
$SdkDir    = Join-Path $LocalDir "rexglue-sdk"
$LogDir    = Join-Path $LocalDir "logs"
$AssetsDir = Join-Path $RepoRoot "assets"
$DistDir   = Join-Path $RepoRoot "dist"
$BuildDir  = Join-Path $RepoRoot "out\build\win-amd64"
$GenDir    = Join-Path $RepoRoot "generated\default"
$StampFile = Join-Path $LocalDir "sdk.stamp"
$PatchFile = Join-Path $RepoRoot "patches\ps3_look.patch"
$PatchMarker = "ps3_look"
$PatchTarget = "src\gpu\xenos\d3d12\command_processor.cpp"
$PythonUrl    = "https://www.python.org/ftp/python/3.13.13/python-3.13.13-embed-amd64.zip"
$PythonSha256 = "8766A8775746235E23CF5AEE5027AB1060BB981D93110577ADCF3508AA0CBD55"
$failed = $false
$sw = [Diagnostics.Stopwatch]::StartNew()

# SHA-256 of a file (without Get-FileHash, which is missing when Windows PowerShell is started from PowerShell 7)
function Get-Sha256($path) {
    $fs = [IO.File]::OpenRead((Resolve-Path -LiteralPath $path).Path)
    try { return ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($fs))).Replace("-", "") }
    finally { $fs.Dispose() }
}

function Ok($msg)   { Write-Host "[ ok ] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "[warn] $msg" -ForegroundColor Yellow }
function Bad($msg)  { Write-Host "[FAIL] $msg" -ForegroundColor Red; $script:failed = $true }

function Git-Run {
    param([string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) { throw ("git " + ($GitArgs -join " ") + " failed (exit code " + $LASTEXITCODE + ")") }
}

# Loads Visual Studio's build environment (the same thing a "Native Tools" prompt does).
function Import-VsEnvironment {
    if ($script:vsLoaded) { return }
    $script:vsLoaded = $true
    $vcvars = Join-Path $script:VsRoot "VC\Auxiliary\Build\vcvars64.bat"
    if (-not (Test-Path $vcvars)) { throw "vcvars64.bat was not found in $($script:VsRoot)" }
    $tmp = Join-Path $env:TEMP "nhl2k10_vsenv.bat"
    Set-Content -Path $tmp -Encoding ascii -Value @("@echo off", "call `"$vcvars`" >nul 2>&1", "set")
    $lines = & $tmp
    Remove-Item $tmp -ErrorAction SilentlyContinue
    foreach ($l in $lines) {
        $i = $l.IndexOf("=")
        if ($i -gt 0) { [Environment]::SetEnvironmentVariable($l.Substring(0, $i), $l.Substring($i + 1), "Process") }
    }
    # Put the Clang that the checks found first, so the build uses it
    if ($script:ClangDir) { $env:Path = $script:ClangDir + ";" + $env:Path }
    Ok "Visual Studio build environment loaded"
}

# One of the SDK's libraries (glslang) needs Python 3 to write a small version header. An installed Python is
# used if it works; otherwise the portable one from python.org is put into .local (nothing gets installed).
# The entries in WindowsApps are skipped: without the Store version they only open the Microsoft Store.
function Get-Python {
    foreach ($c in @(Get-Command python, python3 -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })) {
        if (-not $c -or $c -like "*\WindowsApps\*") { continue }
        $v = ""
        try { $v = [string](& $c -c "import sys; print(sys.version_info[0])") } catch { }
        if ($v.Trim() -eq "3") { Ok "Python: $c"; return $c }
    }
    $dir = Join-Path $LocalDir "python"
    $exe = Join-Path $dir "python.exe"
    if (-not (Test-Path $exe)) {
        Write-Host "Python 3 was not found. Downloading the portable version from python.org (11 MB)..."
        $zip = Join-Path $LocalDir "python.zip"
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        (New-Object Net.WebClient).DownloadFile($PythonUrl, $zip)
        if ((Get-Sha256 $zip) -ne $PythonSha256) { Remove-Item $zip; throw "The Python download is damaged (wrong SHA-256). Run setup again." }
        if (Test-Path $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $dir)
        Remove-Item $zip
    }
    Ok "Python: $exe (portable)"
    return $exe
}

# Runs a program, logs its output to .local\logs, and prints a progress line every 30 seconds.
function Invoke-Step {
    param([string]$Label, [string]$Exe, [string[]]$ToolArgs, [string]$WorkDir, [string]$LogName)
    New-Item -ItemType Directory -Force $LogDir | Out-Null
    $out = Join-Path $LogDir ($LogName + ".out.log")
    $err = Join-Path $LogDir ($LogName + ".err.log")
    $exePath = (Get-Command $Exe).Source
    $quoted = @()
    foreach ($a in $ToolArgs) { if ($a -match '\s') { $quoted += ('"' + $a + '"') } else { $quoted += $a } }
    Write-Host "$Label ... (full log: $out)"
    $t0 = Get-Date
    $p = Start-Process -FilePath $exePath -ArgumentList $quoted -WorkingDirectory $WorkDir -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -PassThru
    $null = $p.Handle
    while (-not $p.HasExited) {
        Start-Sleep -Seconds 30
        $mins = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
        $last = ""
        try { $last = [string](Get-Content $out -Tail 1 -ErrorAction SilentlyContinue) } catch { }
        if ($last.Length -gt 90) { $last = $last.Substring(0, 90) }
        Write-Host ("   ... {0} min   {1}" -f $mins, $last)
    }
    $p.WaitForExit()
    if ($p.ExitCode -ne 0) {
        Write-Host "---- last lines of the output ----" -ForegroundColor Red
        if (Test-Path $out) { Get-Content $out -Tail 20 }
        if (Test-Path $err) { Get-Content $err -Tail 20 }
        throw "$Label failed (exit code $($p.ExitCode)). Full logs: $out and $err"
    }
    Ok ("$Label finished in {0:N1} minutes" -f ((Get-Date) - $t0).TotalMinutes)
}

Write-Host ""
Write-Host "NHL 2K10 Recompiled - setup"
Write-Host ""

# ---- Checks ----
if ([Environment]::Is64BitOperatingSystem) { Ok "64-bit Windows" } else { Bad "64-bit Windows is required" }
if ($RepoRoot.Length -gt 45) { Warn "This folder path is long ($($RepoRoot.Length) characters). If the build fails with strange file errors, move the project to a short path such as C:\NHL2K10" }

$git = Get-Command git -ErrorAction SilentlyContinue
if ($git) { Ok ("Git: " + (& git --version)) } else { Bad "Git was not found (install Git for Windows)" }

# Visual Studio 2022 (any edition)
$VsRoot = "C:\NoVisualStudioFound"
$vswhereExe = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhereExe) {
    $vsPath = & $vswhereExe -latest -products * -version "[17.0,18.0)" -requires Microsoft.VisualStudio.Component.VC.CMake.Project -property installationPath | Select-Object -First 1
    if (-not $vsPath) { $vsPath = & $vswhereExe -latest -products * -version "[17.0,18.0)" -property installationPath | Select-Object -First 1 }
    if ($vsPath) { $VsRoot = ([string]$vsPath).Trim() }
}
if (Test-Path $VsRoot) { Ok "Visual Studio 2022: $VsRoot" } else { Bad "Visual Studio 2022 was not found" }

$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if (-not $cmake) {
    $cm = Get-ChildItem "$VsRoot\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cm) { $env:Path = $cm.DirectoryName + ";" + $env:Path; $cmake = Get-Command cmake -ErrorAction SilentlyContinue }
}
if ($cmake) {
    $line = (& cmake --version | Select-Object -First 1)
    $ver = [regex]::Match($line, '(\d+)\.(\d+)')
    $okver = $ver.Success -and (([int]$ver.Groups[1].Value -gt 3) -or ([int]$ver.Groups[1].Value -eq 3 -and [int]$ver.Groups[2].Value -ge 25))
    if ($okver) { Ok $line } else { Bad "$line - CMake 3.25 or newer is required" }
} else { Bad "CMake was not found (install the C++ CMake tools for Visual Studio)" }

# The SDK needs Clang 22 or newer on Windows. The Clang that comes with Visual Studio 2022 is older (19),
# so every place is checked for its version and the first one that is new enough is used.
$MinClang = 22
$ClangDir = ""
$oldClang = ""
$candidates = @()
$candidates += @(Get-Command clang++ -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
$candidates += "$env:ProgramFiles\LLVM\bin\clang++.exe"
$candidates += "$VsRoot\VC\Tools\Llvm\x64\bin\clang++.exe"
foreach ($c in $candidates) {
    if (-not $c -or -not (Test-Path -LiteralPath $c)) { continue }
    $line = [string](& $c --version | Select-Object -First 1)
    $ver = [regex]::Match($line, 'clang version (\d+)')
    if ($ver.Success -and [int]$ver.Groups[1].Value -ge $MinClang) {
        $ClangDir = Split-Path -Parent $c
        Ok "Clang: $line"
        break
    }
    if (-not $oldClang) { $oldClang = "$line in $(Split-Path -Parent $c)" }
}
if (-not $ClangDir) {
    $how = "Install LLVM with this command, then run setup again: winget install --id LLVM.LLVM -e"
    if ($oldClang) { Bad "Clang $MinClang or newer is required, but only an older one was found ($oldClang). $how" }
    else { Bad "Clang $MinClang or newer was not found. $how" }
}

$drive = (Get-Item $PSScriptRoot).PSDrive
$freeGB = [math]::Round($drive.Free / 1GB)
if ($freeGB -ge 15) { Ok "$freeGB GB free on drive $($drive.Name):" } else { Warn "Only $freeGB GB free on drive $($drive.Name): (15 GB or more is recommended)" }

# Game folder (remembered in .local\game-path.txt)
$GamePathFile = Join-Path $LocalDir "game-path.txt"
if (-not $GameDataRoot -and (Test-Path $GamePathFile)) { $GameDataRoot = (Get-Content $GamePathFile -Raw).Trim() }
if (-not $GameDataRoot) { $GameDataRoot = Read-Host "Path to your extracted NHL 2K10 game folder (the one containing default.xex)" }
$GameDataRoot = $GameDataRoot.Trim().Trim('"')
$xex = Join-Path $GameDataRoot "default.xex"
if (-not (Test-Path -LiteralPath $xex)) {
    Bad "default.xex was not found in '$GameDataRoot'"
} else {
    $size = (Get-Item -LiteralPath $xex).Length
    $hash = Get-Sha256 $xex
    if ($hash -eq $ExpectedSha256) {
        Ok "default.xex matches the supported version (SHA-256 verified)"
    } else {
        Warn "default.xex is NOT the version this port was made with."
        Warn "  yours:     $hash ($size bytes)"
        Warn "  supported: $ExpectedSha256 ($ExpectedSize bytes)"
        Warn "  The generated code only fits the supported version; a different release will probably misbehave."
    }
    foreach ($d in @("0A", "0B", "1A", "1B")) {
        if (-not (Test-Path -LiteralPath (Join-Path $GameDataRoot $d))) { Bad "The game folder has no '$d' file; copy all files from the disc, not only default.xex" }
    }
    if (-not $failed) {
        New-Item -ItemType Directory -Force $LocalDir | Out-Null
        Set-Content -Path $GamePathFile -Value $GameDataRoot -Encoding utf8
        Ok "game files found"
    }
}

if ($failed) {
    Write-Host ""
    Write-Host "Some checks failed. Fix them and run this again." -ForegroundColor Red
    exit 1
}
if ($ValidateOnly) {
    Write-Host ""
    Write-Host "All required checks passed (validate-only mode)." -ForegroundColor Green
    exit 0
}

# ---- SDK: download and patch ----
Write-Host ""
Write-Host "--- ReXGlue SDK $SdkTag ---"
try {
    New-Item -ItemType Directory -Force $LocalDir | Out-Null
    if (-not (Test-Path (Join-Path $SdkDir ".git"))) {
        New-Item -ItemType Directory -Force $SdkDir | Out-Null
        Git-Run @("-C", $SdkDir, "init", "-q")
        Git-Run @("-C", $SdkDir, "config", "core.autocrlf", "false")
        Git-Run @("-C", $SdkDir, "remote", "add", "origin", $SdkRepo)
    }
    $head = (& git -C $SdkDir rev-parse HEAD 2>$null)
    if ($head -eq $SdkCommit) {
        Ok "SDK is already at $SdkTag"
    } else {
        Write-Host "Downloading the ReXGlue SDK (this can take several minutes)..."
        Git-Run @("-C", $SdkDir, "fetch", "--depth", "1", "origin", $SdkCommit)
        Git-Run @("-C", $SdkDir, "checkout", "-q", "-f", $SdkCommit)
        Ok "SDK checked out at $SdkTag"
    }
    Write-Host "Downloading the SDK's bundled libraries (this is the big part)..."
    try {
        Git-Run @("-C", $SdkDir, "-c", "core.autocrlf=false", "submodule", "update", "--init", "--recursive", "--depth", "1")
    } catch {
        Warn "Shallow download failed; retrying with the full history (slower)"
        Git-Run @("-C", $SdkDir, "-c", "core.autocrlf=false", "submodule", "update", "--init", "--recursive")
    }
    Ok "Bundled libraries ready"

    # PS3 look patch: adds the optional gpu.d3d12.ps3_look setting (off by default)
    $target = Join-Path $SdkDir $PatchTarget
    if (Select-String -Path $target -SimpleMatch $PatchMarker -Quiet) {
        Ok "PS3 look patch already applied"
    } else {
        & git -C $SdkDir apply --whitespace=nowarn $PatchFile
        if ($LASTEXITCODE -ne 0) {
            Warn "Patch did not apply cleanly; retrying while ignoring whitespace differences"
            & git -C $SdkDir apply --ignore-whitespace --whitespace=nowarn $PatchFile
            if ($LASTEXITCODE -ne 0) { throw "The PS3 look patch could not be applied" }
        }
        if (Select-String -Path $target -SimpleMatch $PatchMarker -Quiet) { Ok "PS3 look patch applied" } else { throw "The patch reported success but the new code is not in the file" }
    }
} catch {
    Bad $_.Exception.Message
}

# ---- Game: link the game files, generate code, build ----
if (-not $failed) {
    try {
        Write-Host ""
        Write-Host "--- Building the SDK and the game ---"
        # "assets" points at the game folder (the project file refers to assets\default.xex)
        $gameFull = (Resolve-Path -LiteralPath $GameDataRoot).Path.TrimEnd('\')
        $item = Get-Item -LiteralPath $AssetsDir -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            if (([string](@($item.Target)[0])).TrimEnd('\') -ieq $gameFull) { Ok "assets already points at your game files" } else { [IO.Directory]::Delete($AssetsDir) }
        } elseif ($item) {
            if (-not (Test-Path -LiteralPath (Join-Path $AssetsDir "default.xex"))) { throw "A folder named 'assets' already exists here but has no default.xex in it. Move it away and run setup again." }
            Ok "using the game files already in the assets folder"
        }
        if (-not (Test-Path -LiteralPath $AssetsDir)) {
            try { New-Item -ItemType Junction -Path $AssetsDir -Target $gameFull | Out-Null }
            catch { throw ("Could not link your game folder (it has to be on a local drive): " + $_.Exception.Message) }
            Ok "assets now points at $gameFull"
        }

        Import-VsEnvironment
        foreach ($tool in @("clang++", "ninja", "cmake")) {
            if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool is still not available after loading the Visual Studio environment" }
        }

        # A changed SDK or patch means a fresh build tree and freshly generated code.
        $stamp = $SdkCommit + "|" + (Get-Sha256 $PatchFile)
        $haveStamp = (Test-Path $StampFile) -and ((Get-Content $StampFile -Raw).Trim() -eq $stamp)
        if ($Rebuild -or -not $haveStamp) {
            if (Test-Path $BuildDir) { Remove-Item -LiteralPath $BuildDir -Recurse -Force }
            if (Test-Path $GenDir) { Remove-Item -LiteralPath $GenDir -Recurse -Force }
        }

        $sdkPath = $SdkDir.Replace('\', '/')
        $python = (Get-Python).Replace('\', '/')
        $cfgArgs = @("--preset", "win-amd64", ("-DREXSDK_DIR=" + $sdkPath), ("-DPYTHON_EXECUTABLE=" + $python),
                     "-DREXGLUE_BUILD_TESTS=OFF", "-DREXGLUE_ENABLE_FIDELITYFX=OFF", "-DREXGLUE_ENABLE_SANITIZERS=OFF",
                     "-DREXGLUE_ENABLE_TRACY=ON", "-DREXGLUE_USE_D3D12=ON", "-DREXGLUE_USE_VULKAN=OFF")
        if ($Jobs -le 0) {
            $ramGB = [int][math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
            $Jobs = [int][math]::Max(2, [math]::Min(8, [math]::Floor($ramGB / 4)))
            $Jobs = [int][math]::Min($Jobs, [Environment]::ProcessorCount)
        }
        Write-Host "Using $Jobs parallel jobs."

        if (-not (Test-Path (Join-Path $GenDir "sources.cmake"))) {
            Invoke-Step -Label "Configuring" -Exe "cmake" -ToolArgs $cfgArgs -WorkDir $RepoRoot -LogName "configure"
            Invoke-Step -Label "Building the recompiler and generating the game's code from your default.xex" -Exe "cmake" -ToolArgs @("--build", $BuildDir, "--config", "RelWithDebInfo", "--target", "nhl2k10_codegen", "--parallel", [string]$Jobs) -WorkDir $RepoRoot -LogName "codegen"
            if (-not (Test-Path (Join-Path $GenDir "sources.cmake"))) { throw "Code generation finished, but generated\default\sources.cmake was not created" }
            $genFiles = @(Get-ChildItem $GenDir -Recurse -File)
            Ok ("generated code: {0} files, {1:N0} MB" -f $genFiles.Count, (($genFiles | Measure-Object Length -Sum).Sum / 1MB))
        }
        Invoke-Step -Label "Configuring (with the generated code)" -Exe "cmake" -ToolArgs $cfgArgs -WorkDir $RepoRoot -LogName "configure2"
        Invoke-Step -Label "Building the SDK and the game (the longest step)" -Exe "cmake" -ToolArgs @("--build", $BuildDir, "--config", "RelWithDebInfo", "--target", "nhl2k10", "--parallel", [string]$Jobs) -WorkDir $RepoRoot -LogName "build"
        Set-Content -Path $StampFile -Value $stamp -Encoding ascii

        # Stage the dist folder: the program and every DLL it was built with
        $outDir = Join-Path $BuildDir "RelWithDebInfo"
        $exe = Join-Path $outDir "nhl2k10.exe"
        if (-not (Test-Path $exe)) { throw "The build finished but nhl2k10.exe was not created" }
        New-Item -ItemType Directory -Force $DistDir | Out-Null
        Copy-Item $exe $DistDir -Force
        $dlls = @(Get-ChildItem $outDir -Filter *.dll -File)
        foreach ($d in $dlls) { Copy-Item $d.FullName $DistDir -Force }
        $gpuDll = Join-Path $DistDir "rexgpu-xenos-d3d12rd.dll"
        if (-not (Test-Path $gpuDll)) { throw "rexgpu-xenos-d3d12rd.dll is missing next to the game" }
        $text = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($gpuDll))
        if ($text.Contains($PatchMarker)) { Ok "the graphics module contains the PS3 look setting" } else { Warn "the graphics module does not contain the PS3 look setting - check this" }
        $bat = "@echo off`r`ncd /d `"%~dp0`"`r`nstart `"`" `"%~dp0nhl2k10.exe`" --game_data_root=`"$AssetsDir`" --mnk_mode=true --log_level=error %*`r`n"
        Set-Content -Path (Join-Path $DistDir "Launch NHL 2K10.bat") -Value $bat -Encoding ascii
        $bat2 = "@echo off`r`ncd /d `"%~dp0`"`r`nstart `"`" `"%~dp0nhl2k10.exe`" --game_data_root=`"$AssetsDir`" --mnk_mode=true --log_level=error --gpu.d3d12.ps3_look=true %*`r`n"
        Set-Content -Path (Join-Path $DistDir "Launch NHL 2K10 (PS3 look).bat") -Value $bat2 -Encoding ascii
        Ok ("game built: dist\nhl2k10.exe ({0:N1} MB) and {1} DLLs" -f ((Get-Item (Join-Path $DistDir "nhl2k10.exe")).Length / 1MB), $dlls.Count)

        # The game's own icon, read from default.xex by the SDK's rexglue tool (wrapped as a PNG icon file)
        $distIco = Join-Path $DistDir "nhl2k10.ico"
        if (-not (Test-Path $distIco)) {
            try {
                $iconTool = Get-ChildItem (Join-Path $SdkDir "out\win-amd64\RelWithDebInfo") -Filter "rexglue*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
                $iconWork = Join-Path $LocalDir "icon-extract"
                New-Item -ItemType Directory -Force $iconWork | Out-Null
                $iconXex = (Get-Item -LiteralPath (Join-Path $AssetsDir "default.xex")).FullName
                $null = & $iconTool.FullName init achievements $iconXex $iconWork 2>&1
                $png = Join-Path $iconWork "icons\title.png"
                $pb = [IO.File]::ReadAllBytes($png)
                $pw = ([int]$pb[16] -shl 24) -bor ([int]$pb[17] -shl 16) -bor ([int]$pb[18] -shl 8) -bor [int]$pb[19]
                $ph = ([int]$pb[20] -shl 24) -bor ([int]$pb[21] -shl 16) -bor ([int]$pb[22] -shl 8) -bor [int]$pb[23]
                $ms = New-Object IO.MemoryStream
                $bw = New-Object IO.BinaryWriter($ms)
                $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]1)
                $bw.Write([byte]($pw % 256)); $bw.Write([byte]($ph % 256)); $bw.Write([byte]0); $bw.Write([byte]0)
                $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$pb.Length); $bw.Write([uint32]22)
                $bw.Write($pb); $bw.Flush()
                [IO.File]::WriteAllBytes($distIco, $ms.ToArray())
                Ok "saved the game's icon (read from default.xex)"
            } catch { Warn "Could not read the icon from default.xex; the shortcut uses the default icon" }
        }

        if (-not $NoShortcut) {
            $lnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "NHL 2K10 Recompiled.lnk"
            $ws = New-Object -ComObject WScript.Shell
            $sc = $ws.CreateShortcut($lnk)
            $sc.TargetPath = Join-Path $DistDir "Launch NHL 2K10.bat"
            $sc.WorkingDirectory = $DistDir
            $sc.IconLocation = if (Test-Path $distIco) { $distIco + ",0" } else { (Join-Path $DistDir "nhl2k10.exe") + ",0" }
            $sc.Save()
            Ok "desktop shortcut created"
        }
    } catch {
        Bad $_.Exception.Message
        $bl = Join-Path $LogDir "build.out.log"
        if (Test-Path $bl) {
            Write-Host "---- first errors in the build log ----"
            Select-String -Path $bl -Pattern 'error' | Select-Object -First 8 | ForEach-Object { $_.Line }
        }
    }
}

$sw.Stop()
Write-Host ""
if ($failed) {
    Write-Host "Setup stopped. Fix the problem above and run this again; finished steps are skipped." -ForegroundColor Red
    exit 1
}
Write-Host ("Done in {0:N1} minutes. The game is in {1}" -f $sw.Elapsed.TotalMinutes, $DistDir) -ForegroundColor Green
Write-Host "Start it with the desktop shortcut or dist\Launch NHL 2K10.bat"
exit 0
