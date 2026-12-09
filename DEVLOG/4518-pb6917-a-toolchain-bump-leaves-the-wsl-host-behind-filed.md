## Entry 4518 — 2026-12-08 07:49 PST — PB6917: a toolchain bump leaves the WSL host behind (filed)

Filed kb/Work PB6917. After PB6837 moved toolchain.env to gh 2.106.1, uv 0.13.13 and semgrep 1.188.0, the operator box's WSL host still ran gh 2.106.0, uv 0.13.10 and semgrep 1.187.0, so train 20261208T121621Z-b1's PB6431 member reported `LINUX GATE: NOT RUN [toolchain]`. `toolchain.py bump` ends without running or flagging `scripts/wsl/setup-wsl.sh`. The note records the evidence and a fix direction; no code changed.

