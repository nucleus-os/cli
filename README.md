# Nucleus CLI

The Nucleus CLI builds and runs applications that use the Nucleus Swift SDK.
This repository distributes the executable. The [Go source](https://github.com/nucleus-os/nucleus/tree/main/collider/cmd/nucleus)
lives in Nucleus.

## Installation

Installation requires a [stable release](https://github.com/nucleus-os/cli/releases/latest).
If none is available yet, the installers stop before installing anything.

Start with a trusted checkout of this repository. Review the installer
before running it. Install a recent [GitHub CLI](https://cli.github.com/)
with [attestation verification](https://cli.github.com/manual/gh_attestation_verify)
support. No Go, Swift or Collider installation is needed to start the CLI.

On Linux x86_64 or macOS arm64, install curl, jq and shasum, then run

```sh
sh install.sh
export PATH="$HOME/.nucleus/bin:$PATH"
```

On Windows x86_64, open PowerShell 7.4 or later and run

```powershell
./install.ps1
$env:Path = "$HOME\.nucleus\bin;$env:Path"
```

The installer verifies the release manifest and executable against the
signed build provenance from the Nucleus CLI candidate workflow on main.
It checks the executable digest and installs under your account. It leaves
shell profiles untouched. Add the printed PATH change to your profile
to keep the command available in new shells.

## Updates

```sh
nucleus --version --json
nucleus update --check --json
nucleus update
```

The check verifies the latest stable manifest without downloading the
executable. The final command installs a newer verified CLI. Both require
GitHub CLI. Updates leave the project's SwiftPM SDK selection intact.

## Run an application

From a [sample](https://github.com/nucleus-os/samples) or another SwiftPM
application, resolve the package with Swift 6.4.4. The CLI uses the SDK
selected by `Package.resolved`. Desktop commands require CLI v0.0.3 or later.

```sh
swift package resolve
nucleus doctor --json
nucleus build
nucleus run
nucleus run --check --capture first.png --json
```

By default the target is the local desktop. Choose an executable with
`--product NAME` when a package has several. With SDK 0.0.5 or later,
`--check` waits for a presented frame, then closes the application.
Use a new path for each capture. On Windows add `--graphics vulkan`
or `--graphics direct3d12` to require that API. A conflicting application
requirement fails the launch.

On Linux x86_64, choose `--platform android` or `--platform web` for
mobile or browser projects. Run `doctor` with the same platform first.
Add `--yes` to acquire dependencies. Use `nucleus devices --json` and
`--device SERIAL` for Android. On Web a checked launch uses headless
Chromium and captures the canvas.

## Run Windows applications on Linux

The Linux x86_64 cross build supports a single Swift executable target
under `Sources` depending only on the Nucleus product, without SwiftPM
resources or plugins. Install Swift 6.4.4, lld-link, dpkg-deb, tar,
bubblewrap with overlay support and Xvfb. Run
`nucleus doctor --platform windows --proton` in the resolved Swift
package to inspect prerequisites without installing anything.

Starting with v0.0.4, doctor can install the Windows toolchain and
GE-Proton in your user cache. Steam is unnecessary. The CLI verifies the
downloads and checks the installed runner against its pinned SHA-256.
Only after accepting the Microsoft license, run

```sh
XWIN_ACCEPT_LICENSE=1 nucleus doctor --platform windows --proton --yes
```

The license variable is only needed when installing the Microsoft tools.
To supply existing inputs instead, set `NUCLEUS_WINDOWS_ROOT` to the
[cross toolchain](https://github.com/nucleus-os/nucleus/blob/main/collider/internal/fixture/testdata/windows/README.md)
or `NUCLEUS_PROTON_ROOT` to the extracted GE-Proton11-19 runner or
[normalized Proton Experimental build 27263902](https://github.com/nucleus-os/nucleus/blob/main/collider/internal/winproton/winproton.go).
Use absolute paths. Doctor leaves these directories alone.

The runner requires an NVIDIA GPU. Doctor reports the selected render
node. When several GPUs drive displays, set `NUCLEUS_TEST_DRM_RENDER_NODE`
to the intended GPU's render node. Interactive launches need X11 or
XWayland. A checked launch uses private Xvfb. Each launch uses a
disposable prefix without network access.

```sh
nucleus doctor --platform windows --proton
nucleus build --platform windows --proton
nucleus run --platform windows --proton --graphics vulkan --check --capture vulkan.png
nucleus run --platform windows --proton --graphics direct3d12 --check --capture d3d12.png
```
