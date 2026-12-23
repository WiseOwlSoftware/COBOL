      *>--- conformance-case
      *> id: 2002-RV-15_80-p1-2
      *> rules: [2002-RV-15.80-p1, 2014-RV-15.6-T22.86,
      *>    2014-RV-15.92-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.80 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCBEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T PIC X(14).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE (1:14) TO WS-T
           PERFORM UNTIL FUNCTION CURRENT-DATE (1:14) NOT = WS-T
               CONTINUE
           END-PERFORM
           IF FUNCTION WHEN-COMPILED (1:14) <
              FUNCTION CURRENT-DATE (1:14)
               DISPLAY "COMPILED BEFORE NOW"
           ELSE
               DISPLAY "NOT BEFORE NOW"
           END-IF
           STOP RUN.
