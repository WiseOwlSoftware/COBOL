*>--- conformance-case
*> id: sr-14_9_46_3-3-terminate-multi-in-when-and-finally
*> rules: [SR-14.9.46.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: terminate-multi-in-when-and-finally-control
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.46.3 SR3: "A TERMINATE statement that specifies more than
*> one report-name shall not be specified in an exception checking PERFORM
*> statement."
*> The marked statement breaks it in the FINALLY phrase. Fails if only the
*> statements before the first WHEN are checked. The WHEN phrase holds a
*> TERMINATE of one report, which is legal; terminate-multi-in-when has the
*> violation there.
IDENTIFICATION DIVISION.
PROGRAM-ID. SR14946R.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SR14946R.RPT".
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
        TERMINATE R1 R2 *> <<
    END-PERFORM
    TERMINATE R2
    CLOSE F
    DISPLAY "OK"
    STOP RUN.
