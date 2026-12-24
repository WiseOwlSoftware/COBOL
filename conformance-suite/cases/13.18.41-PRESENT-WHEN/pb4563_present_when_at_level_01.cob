*>--- conformance-case
*> id: pb4563_present_when_at_level_01
*> rules: [GR-13.18.41.4-2, 2014-GR-13.18.41.3-2]
*> accept: {from: 2014}
*> output-file: {name: pb4563.txt, expected: pb4563_present_when_at_level_01_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4563, PB4613. Fails on the fault that record is of: Report writer: PRESENT WHEN on a level-01 report group with
*> no LINE clause generates C that does not compile ('rf_N' undeclared).
*> The program is legal, prints `DONE`, and the report file holds the one line `0005`: the first GENERATE (AMT = 0) produces
*> nothing because the level-01 entry is absent, the second prints the detail.
*> §2023:13.15.2: the report group description entry has `[ PRESENT WHEN condition-1 ]` among its clauses, at any level.
*> §2023:13.18.41.4, general rule 2 b): "if the entry is a level-01 entry, the effect on processing is as though the entire
*> report group description were omitted".
*> PRESENT WHEN is a 2002 report-writer clause;
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4563FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "pb4563.txt".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 AMT PIC 9(4) VALUE 0.
REPORT SECTION.
RD RPT.
01 DET TYPE IS DETAIL PRESENT WHEN AMT > 0.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC 9(4) SOURCE AMT.
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    MOVE 0 TO AMT
    GENERATE DET
    MOVE 5 TO AMT
    GENERATE DET
    TERMINATE RPT
    CLOSE RPT-FILE
    DISPLAY "DONE"
    STOP RUN.
