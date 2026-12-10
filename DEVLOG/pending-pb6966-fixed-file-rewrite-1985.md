## PB6966: a 1985 REWRITE of a record description shorter than integer-1 replaces the fixed record

Re-probe (Debug build, `--std 85`): sequential `FD F1 RECORD CONTAINS 10 CHARACTERS`, `01 A1 PIC X(4)`, `01 B1 PIC X(7)`:
REWRITE B1 and REWRITE A1 answered 44 (run `E:/COBOL-coord/scratch/w20262435e/runs/rw-003` is the 2023 arm; the 85 run before
the fix matched the note). Adjudication: §1985:VII.3.8.4 GR3 and §1985:II.2.1.4.1 make every record integer-1 positions
and the one size every I-O operation processes, so the record released equals the one replaced (§1985:VII.4.5.4 GR10 holds);
§2002:14.8.33.3 GR16 counts the bytes of the record referenced by record-name-1, which PB1168 reads as the description's
size, so 2002 and later keep the 44.

Fix: `DialectBehavior.FixedFileRewriteCountsFileRecordSize` (2002, VCR row 7.142, facts file regenerated) read by
`WriteEmitter.RewriteLengthArg`, which sends the runtime's -1 (the file's fixed width, as WRITE) before 2002. After the fix
`--std 85` prints 00 for both and reads back `XYZ       ` and `QQQQBBB   ` (the record area is shared, so the unwritten
tail is what the READ left); `--std 2023` is unchanged (44, records as written).

Goldens: `VII.3.8@1985-RECORD-CLAUSE/pb6966_rewrite_fixed_file_shorter_description` (85) and
`14.9.35-REWRITE/pb6966_rewrite_fixed_file_shorter_description_2002` (portable: unverified, it goes on past a 44).
Relative and indexed files never took this path (the note's relative probe answered 00). The row 1985-GR-VII.3.8.4-3
gained the 85 witness and keeps its re-read. Status-read files re-recorded for the two new tests.
