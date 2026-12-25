*>--- conformance-case
*> id: initiate-multi-in-finally
*> rules: [SR-14.9.21.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: initiate-multi-in-finally-control
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.21.3 SR3: "An INITIATE statement that specifies more than
*> one report-name-1 shall not be specified in an exception checking
*> PERFORM statement." Here it stands in the FINALLY phrase of one, so a
*> compiler that looks at imperative-statement-1 only accepts it and
*> fails. The control names one report there.
IDENTIFICATION DIVISION.
PROGRAM-ID. RW4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RW4.RPT".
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
    PERFORM
        ADD 1 TO N
    WHEN EC-SIZE
        CONTINUE
    FINALLY
        INITIATE R1 R2 *> <<
    END-PERFORM
    TERMINATE R1
    CLOSE F
    DISPLAY "OK"
    STOP RUN.
