      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_28
      *> rules: [2002-RV-15.5-T22.28]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 28 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HIGHALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC S9(3) VALUE -5.
       01 WS-B PIC 99V9 VALUE 1.5.
       01 WS-R1 PIC 999.
       01 WS-R2 PIC 99.9.
       01  WS-R1-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(WS-A) TO WS-R1
           MOVE FUNCTION HIGHEST-ALGEBRAIC(WS-B) TO WS-R2
           MOVE WS-R1 TO WS-R1-E
           DISPLAY WS-R1-E
           DISPLAY WS-R2
           STOP RUN.
