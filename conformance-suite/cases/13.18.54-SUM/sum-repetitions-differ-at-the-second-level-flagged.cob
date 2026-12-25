*>--- conformance-case
*> id: sum-repetitions-differ-at-the-second-level-flagged
*> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4, SR-13.18.54.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: sum_of_an_addend_with_more_levels_of_repetition
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.54.3 SR4 d) (§2014:13.18.54.2 SR4 d, §2002:13.16.52.2 SR3 d): "The maximum number of repetitions of
*> data-name-1 and the subject of the entry shall be equal at each corresponding level taken in order beginning with
*> the lowest level of nesting." Both items have two levels. The lowest level, three columns, is equal; the second is
*> two lines for CELL and four for TOT. The control has two lines for both. Fails if only the lowest level is compared.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMLEV3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMLEV3.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
01  WS-C PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE.
    03  LINE PLUS 1 OCCURS 2 TIMES.
        05  CELL COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SOURCE WS-A.
01  CFF TYPE CF FINAL.
    03  LINE PLUS 1 OCCURS 4 TIMES.
        05  TOT COLUMN 1 PIC 999 OCCURS 3 TIMES STEP 4 SUM CELL. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
