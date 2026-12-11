## Entry 4677 — 2026-12-11 11:18 PST — Nightly 2026-12-11: the toolchain bump (python, gh, uv, semgrep)

The nightly run 48699339260 was red on `latest` alone: `python scripts/toolchain.py latest` printed `BEHIND — python
3.15.2 → 3.15.3; gh 2.106.1 → 2.107.0; uv 0.13.13 → 0.13.14; semgrep 1.188.0 → 1.189.0`. `python scripts/toolchain.py
bump` moved toolchain.env and scripts/cloud/setup-env.sh together. The owner ordered the bump run at once ("Do it now"),
with account 1's session running ("Do the toolchain bump anyway. Coordinate if necessary"). Account 2's loop was stopped
for the window, and account 1 was asked by mailbox to start no gate until the landing.

The hosts follow in the same change. On the Windows dev box: uv by `winget upgrade --id astral-sh.uv`; gh from the
release's MSI (`gh release download v2.107.0 --repo cli/cli`, SHA-256 checked against `gh_2.107.0_checksums.txt`,
installed elevated) because winget's source had no 2.107.0 yet; semgrep by `uv tool install --force semgrep==1.189.0
--python 3.14.10 --managed-python`; Python by the Python Install Manager (`py install --update 3.15`), which refuses
(`FilesInUseError`) while any python.exe of the install runs, so it waits for a host with no gate or loop running.
WSL by `scripts/wsl/setup-wsl.sh`: every tool but CPython moved; `uv python install 3.15.3` found no download
(uv 0.13.14's built-in list predates python-build-standalone's 20261211 release, which carries 3.15.3), so WSL's
interpreter follows the next uv release. The run showed the script reading DONE and exiting 0 over that failure, with
the package step falling through to the system Python under `--python ""` (kb/Work PB7012, fixed here: it now stops
before the Python steps and exits 1 naming every failed step).

The paste of scripts/cloud/setup-env.sh into the cloud environment is the owner's.

The first merge-group run (48857573867) failed both Windows script self-test shards: the new manifest's cache key had
no cache (only main's push run saves one), so the jobs installed every tool, and `install-tool.sh` unpacked the .NET
SDK's zip with `unzip`, which the Windows runner image does not carry (kb/Work PB7013). The zip arm, which only
Windows reaches, now runs Windows' own tar (bsdtar, `$(cygpath -S)/tar.exe`), checked by installing gh 2.107.0
through it into a fresh directory, and by a new Windows-host case of `install-tool.sh --self-test` that installs a zip
built with that tar (the fake assets were tar.gz on every host, so no self-test reached the arm). The cloud copy of the
install block moves with it, so the cloud environment's setup script is pasted again.
