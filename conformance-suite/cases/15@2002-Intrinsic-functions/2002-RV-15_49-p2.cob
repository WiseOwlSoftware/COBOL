      *>--- conformance-case
      *> id: 2002-RV-15_49-p2
      *> rules: [2002-RV-15.49-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.49 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R      PIC S99V99 VALUE 0.
       01 WS-E      PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MIDRANGE (1 4 3)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION MIDRANGE (1 4) * 2
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           IF FUNCTION MIDRANGE (2 3) > 2
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT GT"
           END-IF
           STOP RUN.
