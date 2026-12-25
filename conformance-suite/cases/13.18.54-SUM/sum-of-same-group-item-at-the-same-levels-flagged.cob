*>--- conformance-case
*> id: sum-of-same-group-item-at-the-same-levels-flagged
*> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4, SR-13.18.54.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: sum_addition_times
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:13.18.54.3 SR4 b) (§2014:13.18.54.2 SR4 b, §2002:13.16.52.2 SR3 b): a data-name-1 of the same report group
*> shall be a repeating item "and subject to at least one more level of repetition than the subject of the entry."
*> CELL repeats, but so does TOT, which sums it: one level each, three occurrences each. Fails if it is enough that
*> data-name-1 is a repeating item.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMSAME.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMSAME.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
01  WS-C PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  CELL COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SOURCES ARE WS-A WS-B WS-C.
    05  TOT COLUMN 20 PIC 999 OCCURS 3 TIMES STEP 4 SUM CELL. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
