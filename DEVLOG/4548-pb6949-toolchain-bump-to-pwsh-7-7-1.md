## Entry 4548 — 2026-12-08 21:50 PST — PB6949: toolchain bump to pwsh 7.7.1

The pwsh step that PB6948 put off now that winget carries 7.7.1. With the loop stopped and account 1 holding its gates,
the host was upgraded through winget and `toolchain.py bump` moved `toolchain.env` and `scripts/cloud/setup-env.sh`.
The bump also proposed python 3.15.3. winget does not carry it yet, so `PYTHON_VERSION` stays at 3.15.2 and moves in a
later bump. The cloud environment's setup script needs pasting again.

The branch's first gate in the main worktree stopped `NOT RUN [driver]`: the gate found the test assemblies by globbing
`bin/Debug/*`, and that worktree still held a `net10.0/` build from before the .NET 11 move beside `net11.0/` (PB6951).
The two gate sites and `capture_oracle.py` now name the one target framework `Directory.Build.props` declares, read
through `toolchain.target_framework`, so a stale framework directory no longer matters.

