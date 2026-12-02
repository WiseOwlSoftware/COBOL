## PB6520: FileSupport.cs splits along its jobs, and its 33 stored 1985 code reads are re-sited instead of re-read

**Mechanism.** `FileSupport.cs` declared nine public vocabulary types, the static `HostFile` (seven jobs) and `SharedAppendStream`,
and no type was named after the file. `FileStatus.cs` declared `FileStatusCode`, and two of its methods classified host
exceptions. Wave 20262228 group A made the split (738027284f) but reverted it: the CODE READ LANDING audit refused it because 33
stored 1985 code reads named members it moved. kb/Work PB6614 has since landed `code_reads.py resite`, so a pure move keeps its read.

**Re-probe.** On main 5c6064908b both files were as the note describes. Re-applying 738027284f produced six conflicts, all from later
main work: PB6546 (`ColumnLockProtocol`), PB6433 (`StoreHandle`), the public API and the ABI pin. Each was resolved to main's code
with the moved member's new name. The build was clean: `0 Error(s)`, `0 Warning(s)`.

**Fix shape.** The split itself is unchanged; the full description is in `kb/Work/PB6520/2026-11-30-split-landed.md`. The files
are now:
- `HostFile.cs`, `FileStatusCode.cs`;
- `HostFaultClassifier` (the errno and HRESULT tables, plus `DeleteFileStatus` and `WriteStatus`, which were
  `FileStatusCode.ForDeleteFileFailure` and `ForWriteFailure`);
- `IoAreaSizing`;
- `SharedAppendStream`;
- one file per vocabulary enum.

`HostDirectory` and the `CreateSortWork` move were not made: `HostFileProbeDriftTests` keeps every host question in `HostFile`.
The ABI pin was re-measured with `abi_pin.py repin`.

**Rows.**
- 33 stored 1985 code reads re-sited: all were pure moves, and the landing check now passes.
- 70 inventory rows re-sited by `record_verdicts` batches: 2023 47, 1985 19, 2002 4. GAP is unchanged.
- 12 moved non-canonical citations rewritten. The citation baseline went from 1843 to 1831.

**Tests.**
- Unit, file/store/sharing/lock/ABI filter: 11,221 of 11,222 passed. The one failure was
  `RepositoryRelocateTests.AFileReplacedByABuildThatNoLongerCarriesTheUnit_IsReportedReplaced_NotMalformed`, which passes
  alone (`Passed: 2`) and is unrelated (a lead in the report).
- RepoDrift: `Passed: 270, Failed: 0`.
- `gate.py --audits-only`: GREEN.

The emitted C# cannot change: the only compiler edits are comments and a bind-time constant whose value is the same.
