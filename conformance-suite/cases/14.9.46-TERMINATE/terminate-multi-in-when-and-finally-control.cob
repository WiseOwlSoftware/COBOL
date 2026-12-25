*>--- conformance-case
*> id: terminate-multi-in-when-and-finally-control
*> rules: [SR-14.9.46.3-3]
*> accept: {from: 2023}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of terminate-multi-in-when and of
*> sr-14_9_46_3-3-terminate-multi-in-when-and-finally: each TERMINATE in
*> the exception checking PERFORM names one report.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRMWFC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "TRMWFC.RPT".
DATA DIVISION.
FILE SECTION.
FD F REPORTS ARE R1 R2.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
REPORT SECTION.
RD R1.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC XX VALUE "A=".
RD R2.
01 D2 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC XX VALUE "B=".
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT F
    INITIATE R1 R2
    PERFORM
        ADD 1 TO N
    WHEN EC-SIZE
        IF N = 5
            TERMINATE R1
        END-IF
    FINALLY
        TERMINATE R1
    END-PERFORM
    TERMINATE R2
    CLOSE F
    DISPLAY "OK"
    STOP RUN.
