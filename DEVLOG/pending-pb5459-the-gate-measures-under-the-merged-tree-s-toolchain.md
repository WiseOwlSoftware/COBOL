## PB5459: the gate measures under the merged tree's toolchain; the uv 0.13.12 bump

**The uv bump (cherry-picked from `toolchain-bump-uv-0.13.12`, 99d445ed61).** The nightly (run 46828093477) was red on
`latest` alone: `python scripts/toolchain.py latest` printed `BEHIND — uv 0.13.10 → 0.13.12`. `python
scripts/toolchain.py bump` moved toolchain.env and scripts/cloud/setup-env.sh together. The dev box followed in the same
change by `winget upgrade --id astral-sh.uv` (now `uv 0.13.12 (093e301bd 2026-12-01)`). uv is a host-only tool, so the
gate scope did not change.

**kb/Work PB5459: a toolchain bump stopped every gate in both directions.** The gate held the host to the worktree's
own `toolchain.env`. After the host update, every worktree still on the old manifest stopped `NOT RUN [toolchain]` until
it merged the bumped main, and the refusal told the worker to install the manifest's versions. Two workers doing that
would move a shared host back and forth. Re-probe on this tree: `toolchain.py check --scope gate` compared the host
with `toolchain.load()`, the tree's file; `Host.toolchain` did the same.

**Fix shape.** One rule, `toolchain.expected`: the gate measures under the manifest the change's MERGED tree carries,
because the merge group runs that tree. That is the change's own manifest when it moves the block against its merge
base with origin/main (a bump), else origin/main's. `gate_host.Host.toolchain` and `check --scope gate` (and so
linux-gate.sh) read it, and the readiness hook compares the host with it too. Every refusal now goes through
`toolchain.bump_advice`. It says a worker installs nothing and edits no manifest, because a host's tools move only in a
toolchain bump. That bump is one operator unit, run with the lane idle: bump branch, host update, gate, landing
(toolchain.env's header, DESIGN-test-build-ci.md §1.4). After the landing, no worktree needs to merge main before its
gate runs. The self-input tracer learned `git merge-base` and `git show <rev>:<path>` as history reads keyed by their
revisions (`self_test_inputs.GIT_GRAMMAR`), since the real-host self-test now runs them.

**Tests.** toolchain.py's self-test plants git for each arm. A change that leaves the block alone measures under
origin/main's manifest (a header edit does not count as moving it). A moved block is a bump. A merge base with no
manifest is a bump. No merge base means the tree's own manifest, and the source says why. An unreadable origin/main
raises. The advice differs for a bump. The gate's lanes case asserts the refusal tells no worker to install, the
real-host case asserts the source is named, and the hook's case asserts its ASK-OWNER line carries the same advice.
