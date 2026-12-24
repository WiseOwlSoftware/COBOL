*>--- conformance-case
*> id: pb4550_report_varying_after_source
*> rules: [FMT-13.18.64.2, SR-13.18.64.3-1, SR-13.18.64.3-2, GR-13.18.64.4-1, GR-13.18.64.4-3, 2014-SR-13.18.64.2-2,
*>    2014-GR-13.18.64.3-1, 2014-GR-13.18.64.3-3, 2014-SR-13.18.64.2-1]
*> accept: {from: 2014}
*> output-file: {name: pb4550.txt, expected: pb4550_report_varying_after_source_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4550, PB4613. Fails on the fault that record is of: report writer VARYING clause; its counter is "not defined"
*> when the SOURCE clause precedes VARYING, and prints wrong values when VARYING comes first.
*> The program is legal, in either clause order, and the report file holds two detail lines `11 22 33`: RPT-I is 1, 2 and 3
*> for the three column repetitions, so each picks the next table element.
*> §2023:13.18.64.2: "VARYING { data-name-1"
*> §2023:13.18.64.3: "a multiple LINE or multiple COLUMN clause"
*> §2023:13.18.64.3: "Data-name-1 shall not be defined elsewhere in the source element"
*> §2023:13.18.64.3: "This definition of data-name-1 may be referenced only within the current entry or a subordinate entry"
*> §2023:13.18.64.4: "Each entry containing a VARYING clause establishes an independent temporary integer data item"
*> §2023:13.18.64.4: "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1. If the FROM
*> phrase is absent, 1 is moved to data-name-1"
*> §2023:13.18.64.4: "If the BY phrase is absent, 1 is added to data-name-1"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4550FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT RPT-FILE ASSIGN TO "pb4550.txt".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT-A.
WORKING-STORAGE SECTION.
01 WS-A PIC 99 VALUE 12.
01 WS-B PIC 99 VALUE 5.
01 WS-T.
05 WS-E PIC 99 OCCURS 3 VALUE 7.
REPORT SECTION.
RD RPT-A
PAGE LIMIT IS 20 LINES.
01 RPT-DET TYPE IS DETAIL LINE PLUS 1.
05 COLUMN 1 4 7 PIC 99 SOURCE IS WS-E (RPT-I) VARYING RPT-I.
PROCEDURE DIVISION.
MOVE 11 TO WS-E (1)
MOVE 22 TO WS-E (2)
MOVE 33 TO WS-E (3)
OPEN OUTPUT RPT-FILE
INITIATE RPT-A
GENERATE RPT-DET
GENERATE RPT-DET
TERMINATE RPT-A
CLOSE RPT-FILE
STOP RUN.
