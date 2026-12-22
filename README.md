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

Building an app requires additional tools. Android builds currently
require Linux x86_64 and an Android-enabled SDK. Check the selected
project with `nucleus doctor --platform android` before installing tools.
