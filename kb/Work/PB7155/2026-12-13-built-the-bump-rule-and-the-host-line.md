# PB7155 — built: the bump asks every installer, and a session is told when its Linux host is off the manifest

## What is built

- **The bump rule** (`scripts/toolchain.py`, `_python` and `uv_pythons`). The CPython `latest` offers and `bump` takes
  is the newest stable release that EVERY installer of the manifest can supply: `actions/setup-python`'s list, and the
  download list of uv's newest release for Linux x86-64 glibc, the platform of the hosts that install CPython with uv
  (WSL and the cloud image). A newer release only one of them carries is a warning that names the installer lacking
  it; so is a manifest that already names one. uv's newest release is read once and answers its own row too.
- **The host line** (`toolchain.linux_host`, `scripts/hooks/tooling_check.py` `linux_host_line`). On a Windows box the
  SessionStart readiness check compares the WSL distribution `scripts/linux-gate.sh` runs itself in with the manifest,
  in the gate scope, each version command run there through `wsl.exe` in a login shell. A host off the manifest is
  ASK-OWNER, naming each tool and what it stops. A host that does not answer is asked once and is UNREAD. A box with
  no WSL, a Linux host and a cloud session print N/A. `python scripts/toolchain.py linux-host` prints the same rows
  and a verdict.

## What was measured

- uv's download list at tag 0.13.14 (the manifest's uv): 6816 rows, the newest stable CPython 3.15.2, no row for
  3.15.3. At tag 0.13.15: 6976 rows, 80 of them for 3.15.3. So the rule would have held the manifest at 3.15.2 on the
  day of the bump, and takes 3.15.3 with uv 0.13.15.
- The WSL host, read by the new command: every tool on the manifest but the interpreter.

      MISMATCH python 3.15.2 — toolchain.env names 3.15.3
      === TOOLCHAIN: RED — linux-host: python 3.15.2 (toolchain.env 3.15.3); scripts/linux-gate.sh stops NOT RUN on this box ...

- One comparison through `wsl.exe` took 0.79 s with the distribution running.

## Proof

- `python scripts/toolchain.py --self-test`: `=== TOOLCHAIN SELF-TEST: PASS ===`. Its replays: a CPython uv cannot
  install is not the target and `bump` leaves the manifest's; a manifest that already names one keeps it and the
  warning names the installer and its hosts; with a list that holds it, it is the target and `bump` takes it; a Linux
  host whose interpreter is not the manifest's is RED naming it.
- `python scripts/hooks/tooling_check.py --self-test`: `=== TOOLING_CHECK SELF-TEST: GREEN ===`.
- The readiness check on this box, before the host's update: `ASK-OWNER toolchain of the Linux host (WSL) — python
  3.15.2 (toolchain.env 3.15.3) — scripts/linux-gate.sh stops NOT RUN on this box while a tool it runs differs ...`.

## The host, brought to the manifest

The owner ran `scripts/wsl/setup-wsl.sh` in WSL from `main`, whose manifest named uv 0.13.14. It installed that uv and
stopped where the count above says it must:

    error: No download found for request: cpython-3.15.3-linux-x86_64-gnu
    [wsl-tooling] FAILED: cpython cpython 3.15.3 not found after its install; packages, pypkgs and the host check

So the bump is part of this change, as a commit of its own: `python scripts/toolchain.py bump` moved `UV_VERSION`
from 0.13.14 to 0.13.15 in `toolchain.env` and in its copy in `scripts/cloud/setup-env.sh`, and nothing else (every
other tool read LATEST). It was checked first that uv 0.13.15 lists CPython 3.15.3 for Linux x86-64 glibc and that
0.13.14 does not. uv is a host-scope tool, so no gate reads it: `python scripts/toolchain.py check --scope gate` under
the bumped manifest read GREEN while the Windows box still carried uv 0.13.14, and the bump opens no window in which
another gate on the host stops.

The owner then ran the script from this change's worktree, and updated the Windows box's uv with winget:

    [wsl-tooling] uv 0.13.15 ok
    [wsl-tooling] cpython 3.15.3 ok
    === TOOLCHAIN: GREEN — host: dotnet-sdk 11.0.101, python 3.15.3, jdk 27.0.1, pwsh 7.7.1, git-linux 2.56.1, gh 2.107.0, jq 1.8.2, uv 0.13.15, semgrep 1.189.0 ===
    [wsl-tooling] DONE

Read from Windows with the new command and the readiness check:

    === TOOLCHAIN: GREEN — linux-host: dotnet-sdk 11.0.101, python 3.15.3, jdk 27.0.1, pwsh 7.7.1, git-linux 2.56.1, gh 2.107.0, jq 1.8.2 ===
    OK        toolchain of the Linux host (WSL) — ...: scripts/linux-gate.sh can run here

## What is left, and whose it is

The cloud environment's setup script, pasted again from `scripts/cloud/setup-env.sh` once this change is on `main`: the
owner's, since the environment is an account setting. The cloud image installs CPython with uv as WSL does, so until
then a cloud session's image is expected to fail at the same step.
