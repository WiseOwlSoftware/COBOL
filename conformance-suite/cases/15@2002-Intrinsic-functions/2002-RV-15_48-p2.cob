      *>--- conformance-case
      *> id: 2002-RV-15_48-p2
      *> rules: [2002-RV-15.48-p2, 2014-FMT-15.56.1, 2014-FMT-15.57.1,
      *>    2002-FMT-15.48.1, 2002-FMT-15.49.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.48 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 99.
       01 R2 PIC 99.
       01 R3 PIC 99.
       01 R4 PIC 99.
       01 R5 PIC 99.
       01  R1-E PIC Z9.
       01  R2-E PIC Z9.
       01  R3-E PIC Z9.
       01  R4-E PIC Z9.
       01  R5-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION MEAN(1 2 6) + 1
           COMPUTE R2 = FUNCTION MEDIAN(1 5 9) * 2
           COMPUTE R3 = FUNCTION MIDRANGE(2 10) - 1
           COMPUTE R4 = FUNCTION MOD(11 4) + 10
           COMPUTE R5 = FUNCTION NUMVAL("12") + 1
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MOVE R3 TO R3-E
           DISPLAY R3-E
           MOVE R4 TO R4-E
           DISPLAY R4-E
           MOVE R5 TO R5-E
           DISPLAY R5-E
           IF FUNCTION MEAN(4 8) > 5
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           STOP RUN.
