# PB6520 — the split lands with its code reads re-sited, not re-read (wave 20262256 group A)

**What changed since the 2026-11-30 and 2026-12-01 addenda.** kb/Work PB6614 landed `code_reads.py resite`: a member that moved
with its text unchanged keeps its stored read, re-pointed. Wave 20262256 group A re-applied the split of wave 20262228 group A
(738027284f, described in `2026-11-30-split-landed.md`) onto main 5c6064908b. Six conflicts came from main's later work:
PB6546's `ColumnLockProtocol` in `HandleColumnLockHost.cs`, PB6433's `StoreHandle` in `KeyedConnector.cs` and two drift tests,
the public API and the ABI pin. Each was resolved to main's code with the moved member renamed, and the pin was measured again
with `abi_pin.py repin`.

**The code reads.** `code_read_landing.py --rev HEAD --base origin/main` named 33 stored 1985 reads. All 33 were pure moves
(`RE-SITE, no re-read (33 row(s))`). Each was re-sited with `code_reads.py resite --edition 1985 <rule> --base origin/main`
(`confirmed, 0 entr(ies) still moved`, 33 times). The landing check then printed `no stored code read names code this change
moves or rule text this change changes`.

**The inventory rows.** Three `record_verdicts` batches re-site the code-locations that named `FileSupport.cs` or `FileStatus.cs`:
2023 (47 rows), 1985 (19) and 2002 (4). Each batch retires the old spelling with the reason "moved unchanged". Rows whose
notes named `ForWriteFailure`, `ForDeleteFileFailure` or the classifier's old owner were restated with the new name. GAP did not
change: 2023 0 → 0, 1985 0 → 0, 2002 1025 → 1025.

**The citations that moved.** The comments that moved into `FilePresence.cs`, `HostFile.cs` and `WriteAdvance.cs` carried 12
baselined non-canonical designators (`item 6 a)`, `GR25 e)`). They now read `GR6a`/`GR6b` and `GR25a`–`GR25f`, and
`cite-resolve-baseline.json` shrank from 1843 to 1831 entries.
