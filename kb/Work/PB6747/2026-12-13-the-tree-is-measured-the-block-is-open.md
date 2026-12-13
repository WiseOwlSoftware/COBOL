# PB6747: the measuring step is built: a wrapper's figure is its tree's; the block at moderate load is still open (2026-12-13)

kb/Work PB7076 (branch pb7076-observer-tree, `docs/rearchitecture/DESIGN-landing-pipeline.md` section 3.3) builds the
step the 2026-12-04 addendum (`2026-12-04-wrapper-own-cpu-is-not-the-child.md`) put first. The note stays `open`.

**Removed: the processor time that was the shell's.** The observer measures the child's whole tree: the job's
accounting on Windows, every process that ran in it, ended or not; on Linux the group's `utime + stime + cutime +
cstime`. A timeout reads "its tree had used X s of processor time; N live process(es): process <id> (<name>), …", so for
`ListingCliTests`' probe the figure is `cmd.exe`'s and `cobol`'s together, and the `cobol` process is named.
`ProcessObservationDriftTests.AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells` (Unit) replays it from
`train-lane-20261203T015015Z-gate1.log` lines 51 to 67 ("0.0 s of processor time itself"): a shell whose child spins
for 0.5 s reports at least that. With the root's processor time put back, it fails on Windows (the tree read 0.03 s).

**Still open, and why.** The note's table is mostly not wrappers: a NIST program, a compile, `MessagingProcessTests`'
and `PlatformAssumptionTests`' live children and `git` each do their own work, so their figures read the same with the
tree as without it, and their 120-360 s off the processor on a host 53-61 % busy is unexplained. The note's next step is
unchanged: measure the host while a stall happens (per-process disk and file-system wait, the Defender scan queue), fix
that cause, and bind any classifier row to the measured host signal, never to low processor time alone. No witness of
this change replays that block.
