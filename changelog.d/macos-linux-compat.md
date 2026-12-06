## Summary (ELI5)

The setup script used a few Linux-only tricks, so it broke on a Mac. Now it works on both Linux and macOS. A new `.gitattributes` file also makes sure PowerShell files keep Windows line endings and shell scripts keep Linux line endings.

## What changed

- `setup.sh` has a new `resolve_path` function that replaces both uses of `readlink -f`, which macOS does not fully support.
- `setup.sh` uses `gtimeout` from Homebrew coreutils when `timeout` is missing on macOS.
- `setup.sh` no longer fails on an empty `active` list under bash 3.2, the bash that macOS ships.
- `setup.sh` finds the VS Code user folder in `~/Library/Application Support/Code/User` on macOS, through the new `vscode_user_dir` function.
- New `.gitattributes` sets CRLF for `*.ps1`, `*.psm1`, `*.psd1`, `*.ps1xml`, `*.bat` and `*.cmd`, and LF for shell, Python and other text files.

## What you need to do

Nothing
