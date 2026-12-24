*>--- conformance-case
*> id: pb4562_generate_qualified_by_report
*> rules: [SR-14.9.16.3-1, 2014-SR-14.9.15.2-1]
*> accept: {from: 2014}
*> output-file: {name: pb4562.txt, expected: pb4562_generate_qualified_by_report_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4562, PB4613. Fails on the fault that record is of: GENERATE detail-name OF report-name is refused: "'DET IN
*> RPT' is not defined".
*> The program is legal, prints `DONE`, and the report file holds the one detail line `007`.
*> §2023:14.9.16.3, syntax rule 1: "Data-name-1 shall name a detail report group. It may be qualified by a report-name.".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4562FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "pb4562.txt".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 AMT PIC 9(3) VALUE 7.
REPORT SECTION.
RD RPT.
01 DET TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 9(3) SOURCE AMT.
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    GENERATE DET OF RPT
    TERMINATE RPT
    CLOSE RPT-FILE
    DISPLAY "DONE"
    STOP RUN.
