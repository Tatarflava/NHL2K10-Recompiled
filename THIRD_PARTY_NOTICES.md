# Third-party notices

This project builds on the software below. Their licenses apply to their code.

## ReXGlue SDK (BSD 3-Clause)

https://github.com/rexglue/rexglue-sdk

patches/ps3_look.patch modifies src/gpu/xenos/d3d12/command_processor.cpp and src/gpu/xenos/host/d3d12/d3d12_settings.h from the ReXGlue SDK, and the build uses the SDK at version 0.15.0. The SDK's license text, copied unchanged:

    Copyright (c) 2026, Tom Clay <tomc@tctechstuff.com>
    
    Portions of this software are derived from the Xenia project:
    Copyright (c) 2022, Ben Vanik and Xenia project contributors
    https://xenia.jp
    
    All rights reserved.
    
    Redistribution and use in source and binary forms, with or without
    modification, are permitted provided that the following conditions are met:
    
    1. Redistributions of source code must retain the above copyright notice, this
       list of conditions and the following disclaimer.
    
    2. Redistributions in binary form must reproduce the above copyright notice,
       this list of conditions and the following disclaimer in the documentation
       and/or other materials provided with the distribution.
    
    3. Neither the name of the copyright holder nor the names of its
       contributors may be used to endorse or promote products derived from
       this software without specific prior written permission.
    
    THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
    AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
    IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
    DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
    FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
    DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
    SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
    CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
    OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
    OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

## Xenia (BSD 3-Clause)

https://github.com/xenia-project/xenia

Parts of the ReXGlue SDK are derived from Xenia. The SDK license text above carries its copyright notice.

## NHL 2K8 Recompiled (GPL-3.0)

https://github.com/anishchandra24/NHL2K8-Recompiled

The setup program in `installer/` (Installer.cs, Uninstaller.cs, build-installer.ps1) is based on the setup program of NHL 2K8 Recompiled by anishchandra24, which is released under the GNU General Public License v3.0, the same license as this project. It was adapted for NHL 2K10: the gamertag, firewall, legend names and roster import parts were removed, and the uninstaller moves the saves (which NHL 2K10 Recompiled keeps in `dist\user`) to the Documents folder instead of deleting them, unless asked to.
