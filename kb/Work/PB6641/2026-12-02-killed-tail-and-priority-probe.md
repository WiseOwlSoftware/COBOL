# PB6641: the observer now records a killed build's tail; the priority hypothesis is refuted (operator, 2026-12-02)

**Third day, same red.** The gate of branch `toolchain-bump-uv-0.13.12` (run 000001-20261202T101619Z, a change of
`toolchain.env`, `scripts/cloud/setup-env.sh` and a DEVLOG entry only) was RED on this case alone: two attempts TimedOut at
360,000 ms with 10.6 s and 9.6 s of the build's own processor time, the host 100 % busy (Conformance 29,947/29,947, Unit
43,878/43,878, RepoDrift 250 of 251). The same test passed alone in 28 s at 02:47 local on the same worktree, with the host
91-100 % busy from another gate's build.

**Why three days gave no cause.** `ProcessObserver.Observe` discarded everything a killed process had written: the
`-v:detailed` log that says which target and node the build stood in when it was killed was the one piece of evidence the note's
fix asks for, and it was thrown away on every occurrence. The change on branch `pb6641-observer-records-killed-tail` drains
both streams into buffers the timeout can read while the child runs, and appends one `KILLED-TAIL` record per kill to the
observation log (the last 40 non-blank lines of each stream, each stream's line count). It still returns nothing to the caller.
Witness: with `WISEOWL_COBOL_RUN_TIMEOUT_MS=5000` the test's Release build is killed at 15 s and the log holds `KILLED-TAIL
dotnet build ... :: stdout (last 40 of 9662 line(s)): ... 1:9>Target "_InitializeBitbucketGitSourceLinkUrl" ...`
(`E:\COBOL-coord\scratch\pb6641-witness2.observations.log`).

**A hypothesis refuted.** A sample at 02:47 showed another build's MSBuild server (`nodemode:8`) at BelowNormal with its
worker nodes (`nodemode:1 /low:false`) and its `VBCSCompiler` (650 s of processor time) at Normal, which suggested that a
gate's `-Priority BelowNormal` does not reach its build nodes, so a gate's build would starve another gate's BelowNormal test
hosts. A probe refutes that for a gate's own build: `dotnet build WiseOwl.Cobol.sln --no-incremental -m -nodeReuse:false`
started from a BelowNormal process ran its 13 nodes, 6 `csc` and 2 `crossgen2` all at BelowNormal. Where the Normal nodes of
the sample came from is not established; a build started at Normal (outside any gate) is the likely source.

**Next.** The next occurrence's `KILLED-TAIL` names the target the build waited in. Fix that cause; the note stays open.
