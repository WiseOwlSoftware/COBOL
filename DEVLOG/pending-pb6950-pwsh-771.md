## PB6950: toolchain bump to pwsh 7.7.1

The second half of PB6948. Once winget carried PowerShell 7.7.1, the host was upgraded with account 2's loop stopped and
account 1 holding gates; the MSIX applied at the session restart, and `toolchain.py check` reads GREEN on the host.
`toolchain.py bump` moved `PWSH_VERSION` in `toolchain.env` and the cloud copy in `scripts/cloud/setup-env.sh`. Python
3.15.3, released since, moves in a bump of its own. The cloud environment's setup script needs pasting again.
