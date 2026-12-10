## PB6070: a LINE SEQUENTIAL file's RECORD IS VARYING maximum above every description bounds its READ

Mechanism: `RecordArea.MaxRecordSize`, the bound of §2023:14.9.30.4 GR15's truncation, was the widest record description. For a
`RECORD IS VARYING ... TO integer-3` whose integer-3 exceeds every description (legal, §2023:13.18.43.3 SR4) a 100-column line
(FD 80, TO 120) came back `06` with 80 positions and the rest on the next READ. §2023:13.18.43.4 GR7 makes integer-3 the maximum of any
record of the file, so the line is one record. New `FileModel.RecordReadBound` widens the registered `recordMax` to integer-3 for that
case only (Format 3 keeps the descriptions, GR18; Format 1 cannot reach a line sequential file, COBOL2605).

Re-probe: item 1 reproduced (`FS=06 L=080`, then `FS=00`), fixed (`FS=00 L=100`). Item 2 (RELEASE of a short record in a fixed SD) and
item 3 (INTO over a fixed-form variable-length record) did not reproduce as defects: the first is §2023:14.9.40.4 GR16's own case and
unobservable (`RETURN INTO` and `GIVING` give the same padded record), the second is a structural group move whose source is the
record area (§2023:8.5.1.12.1). Both are recorded in the note, DISCHARGED.

Goldens: `14.9.30-READ/pb6070_line_sequential_varying_max_above_descriptions` (accept 2023) and
`pb6070_line_sequential_varying_refused_below_2023`; `status-reads/2023.json` re-recorded for the new case.

Review round 1: the REWRITE of such a record wrote spaces over the positions past the description, because the program's record
area ends at the description and the runtime space-filled the image to the DEPENDING length. The positions belong to the record area
(§2023:13.18.43.4 GR2), and the connector holds them as the current record's tail: `RecordArea.WithAreaTail` writes them back in every
REWRITE (line and record sequential, relative, indexed). The record sequential and relative REWRITE had the same defect before PB6070
(control on main: columns 111-120 lost). Goldens `14.9.35-REWRITE/pb6070_rewrite_line_sequential_past_description` and
`pb6070_rewrite_record_relative_past_description`.
