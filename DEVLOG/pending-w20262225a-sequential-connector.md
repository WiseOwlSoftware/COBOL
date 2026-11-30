## Sequential connector: START-established READ PREVIOUS, one WRITE admission, an allocation-free READ path

Wave 20262225 group A, first slice (PB6527, PB6528, PB6530); stopped at STOP-loop with PB6529, PB6525, PB6433, PB6434,
PB6520, PB6229, PB6296 and PB6297 still open.

**PB6527 (defect).** Re-probe on the pre-fix build: a five-record sequential file, `START LAST` then `READ PREVIOUS`, delivered
R3; §2023:14.9.30.4 GR21 b says an indicator established by a prior successful OPEN or START selects its record "regardless of
whether NEXT or PREVIOUS is specified", so R5. `TargetReadOrdinal` treated `_readOrdinal == 0` as the only inclusive
indicator and its comment said START had no sequential arm, which `StartFirstLast` disproved. `_startEstablished` now marks a
START-established indicator (set after the START's reposition, cleared by every `SeekToRecord`, every OPEN and the READ that
uses it). After the fix: R5, then R4. The relative and indexed arms already agreed (probed). Golden
`14.9.30-READ/pb6527_read_previous_after_start_seq` (2002 and later, with the at-end '10', the empty file's '23' and the '46'
after it) and its 85 refusal.

**PB6528 (extract).** `AdmitWrite` is the one admission of a sequential WRITE, asked by the plain and the print arm in one
order (the lock request last, PB2848). The plain arm now reroutes a print or LINAGE file's WRITE before admission, which does
not change behaviour because the print arm asks the same checks. The REWRITE arms share `InPlaceStream`, and the lock request
moved into the one `OverwriteInPlace`.

**PB6530 (extract, performance).** A READ allocated a blank record area, a fresh `char[]` and the record string. Now the blank
area is kept per connector, one frame buffer and one line builder are reused, and an ASCII line decodes to itself. New
`SequentialReadAllocationDriftTests`: 552/552/1328 B per READ (fixed/varying/line) before, 184 B (one 80-character string)
after. The SEQHOT BenchmarkDotNet run fails on this host (`GetRuntimeVersion not implemented for NotRecognized`).

Targeted tests: Conformance pb6527/pb352/start 31/31; Unit sequential/commit/write 1408/1408 and 4612/4612; Conformance
write/rewrite/linage 1198/1198, read/seq/line 3349/3349, NIST SQ/RW/ST 605/605, line/utf/national 2319/2319.
