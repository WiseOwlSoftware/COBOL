# PB7076: the tracked-file list is handed down; the observer's tree is still open (2026-12-12, wave 20262477 group B)

**Landed on branch w20262477b-gate: the tracked-file list.** The gate runs `git ls-files -z` once, in its own process
before any test host starts (`gate_host.Host.tracked_files`, called from `Gate._tested` through `Legs.list_tracked`),
writes it to `<run>/tracked-files.z` and names it in `WISEOWL_COBOL_TRACKED_FILES` for every host (`gate_host.host_env`:
the exclusive stage's, the preflight's and the population's). `TrackedTree.List` reads that file when the variable is set
and lists the tree itself only outside a gate. A gate that cannot list its tree ends NOT RUN (`driver`), never a partial
list. Witnesses: gate self-test `case_10` (test_preflight.py: one file, every host); `TrackedTreeHandedListDriftTests`
(the list a host reads equals the tree's listing, run both handed and unhanded; the reader splits `-z` bytes verbatim).
This removes the `git ls-files` hang class: 3 gates, 2.2 h in the PB7073 measurement.

**Still open: the observer owns the process tree.** `ProcessObserver` still measures and kills the one process it starts,
so the child-no-output class (9 gates, 5.8 h) and the file-in-use class (3 gates, 2.2 h) are not yet addressed. The sound
shape needs the job at the child's BIRTH: `HostBoundChildren`'s own record shows that assigning a started child to a job
loses a race to a child that has already made a job of its own (`ERROR_ACCESS_DENIED`, five gate reds of
`ArchReviewFleetDriftTests`). On Windows that means launching through `CreateProcessW` with a
`PROC_THREAD_ATTRIBUTE_JOB_LIST` attribute and the observer's own pipes, instead of `Process.Start`. The holder of a file
still held after the tree is empty is read through the Restart Manager (`RmGetList`). On Linux the child leads its own
process group. That launcher is its own mechanism for `tests/_shared/`, beyond this group's turn budget. It is the next
step of this note, and the note stays `open`.

**Sites (this landing):** `scripts/gate_host.py` (`host_env`, `Host.tracked_files`), `scripts/gate_legs.py` (`Legs.list_tracked`, `Legs.run_hosts`), `scripts/gate.py` (`Gate._tested`), `scripts/gate_fake_host.py` (`FakeHost.tracked_files`), `scripts/selftests/gate/test_preflight.py` (`case_10_every_host_is_handed_the_runs_tracked_file_list`), `tests/_shared/TrackedTree.cs` (`TrackedTree`), `tests/WiseOwl.Cobol.Tests.RepoDrift/TrackedTreeHandedListDriftTests.cs` (whole: a new test class), `scripts/build_targets.json` (whole: one judged read), `docs/rearchitecture/DESIGN-landing-pipeline.md` (§0, §3.3)
