*>--- conformance-case
*> id: pb4561_next_page_with_reset
*> rules: [GR-13.18.37.4-6, 2014-GR-13.18.37.3-6]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4561, PB4613. Fails on the fault that record is of: report writer NEXT GROUP IS NEXT PAGE WITH RESET is refused
*> ('syntax error, unexpected WITH').
*> The program is legal. It prints `DONE`; the report file holds three pages, each with page heading `001` (PAGE-COUNTER is
*> reset to 1 after every page advance) and one detail line, `001`, `002`, `003`.
*> §2023:13.18.37.2: the general format `NEXT GROUP IS { integer-1 | PLUS integer-2 | NEXT PAGE [ WITH RESET ] }`.
*> §2023:13.18.37.4, general rule 6: "If the WITH RESET phrase is present, the value of PAGE-COUNTER for the report is set to
*> 1 (one) immediately after the page feed caused by the next page advance".
*> §2023:A.4.11: Report Writer is an optional element and the list names the "NEXT GROUP clause (13.18.37)".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4561FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "ng1.out".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 N PIC 9(3) VALUE 0.
REPORT SECTION.
RD RPT PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 9.
01 HDR TYPE PAGE HEADING LINE 1.
   05 COLUMN 1 PIC 9(3) SOURCE PAGE-COUNTER.
01 DET TYPE DETAIL LINE PLUS 1 NEXT GROUP IS NEXT PAGE WITH RESET.
   05 COLUMN 5 PIC 9(3) SOURCE N.
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    PERFORM 3 TIMES
        ADD 1 TO N
        GENERATE DET
    END-PERFORM
    TERMINATE RPT
    CLOSE RPT-FILE
    DISPLAY "DONE"
    STOP RUN.
