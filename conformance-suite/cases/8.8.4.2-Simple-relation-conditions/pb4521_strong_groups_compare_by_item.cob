*>--- conformance-case
*> id: pb4521_strong_groups_compare_by_item
*> rules: [GR-8.8.4.2.12-p2, 2014-GR-8.8.4.1.1.9-p1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4521, PB4613. Fails on the fault that record is of: TYPEDEF STRONG: comparison of strongly-typed groups is a
*> byte compare.
*> §2023:8.8.4.2.12: "When two strongly-typed group items are compared, each elementary item of the first operand is compared
*> with the corresponding elementary item of the second operand, in accordance with the rules for comparison of elementary
*> items", until a pair is unequal. In T1 the keys are equal and AMT-VAL compares -5 with 3 numerically, so WS-P is less than
*> WS-Q: `T1 LT`. In T2, 10 > 9: `T2 GT`. it is unchanged in 2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4521FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AMT-T TYPEDEF STRONG.
   05 AMT-KEY PIC X(2).
   05 AMT-VAL PIC S9(3).
01 WS-P TYPE AMT-T.
01 WS-Q TYPE AMT-T.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "AA" TO AMT-KEY OF WS-P
    MOVE "AA" TO AMT-KEY OF WS-Q
    MOVE -5 TO AMT-VAL OF WS-P
    MOVE 3 TO AMT-VAL OF WS-Q
    IF WS-P < WS-Q DISPLAY "T1 LT" ELSE DISPLAY "T1 NOT LT" END-IF
    MOVE 10 TO AMT-VAL OF WS-P
    MOVE 9 TO AMT-VAL OF WS-Q
    IF WS-P > WS-Q DISPLAY "T2 GT" ELSE DISPLAY "T2 NOT GT" END-IF
    STOP RUN.
