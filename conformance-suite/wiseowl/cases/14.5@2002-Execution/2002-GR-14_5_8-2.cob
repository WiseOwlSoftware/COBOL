*>--- conformance-case
*> id: 2002-GR-14_5_8-2
*> rules: [2002-GR-14.5.8-2]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.8 GR2: "the alignment of the data is specified by the implementor". WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-61): one conversion to the nearest value of the receiving format, ties to even,
*> binary32 for FLOAT-SHORT and binary64 for FLOAT-LONG. 16777217 lies half way between two binary32 values, and the
*> even one is 16777216; binary64 holds it exactly. 2.5 is exact in both. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLTALIGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F-SHORT USAGE FLOAT-SHORT.
01 F-LONG USAGE FLOAT-LONG.
01 N-OUT PIC Z(8)9.9.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 16777217 TO F-SHORT
    MOVE F-SHORT TO N-OUT
    DISPLAY "SHORT " N-OUT
    MOVE 16777217 TO F-LONG
    MOVE F-LONG TO N-OUT
    DISPLAY "LONG  " N-OUT
    MOVE 2.5 TO F-SHORT F-LONG
    IF F-SHORT = F-LONG DISPLAY "SAME" ELSE DISPLAY "NOT SAME" END-IF
    STOP RUN.
