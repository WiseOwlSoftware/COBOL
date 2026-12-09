## PB6948: toolchain bump to dotnet-sdk 11.0.101 and pwsh 7.7.1

The nightly's `latest` job was BEHIND on two tools, and the owner released the held bump. `toolchain.py bump` moved
`toolchain.env` and the cloud copy in `scripts/cloud/setup-env.sh`; the Windows host was upgraded through winget with
account 2's loop stopped and account 1 told to start no gate. `global.json` keeps `11.0.100` with `latestMinor`
roll-forward, as earlier patch bumps did. The cloud environment's setup script needs pasting again.
