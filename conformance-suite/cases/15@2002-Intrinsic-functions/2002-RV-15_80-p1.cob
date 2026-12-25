      *>--- conformance-case
      *> id: 2002-RV-15_80-p1
      *> rules: [2002-RV-15.80-p1, 2014-RV-15.6-T22.86,
      *>    2014-RV-15.92-p1, 2002-RV-15.5-T22.75, RV-15.6-T21.93,
      *>    RV-15.99.1-p1, RV-15.99.3-2, 2014-RV-15.92.2-2,
      *>    2002-RV-15.80.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.80 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(21).
       01 WS-B PIC X(21).
       01 WS-T PIC X(14).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED TO WS-A
           MOVE FUNCTION CURRENT-DATE (1:14) TO WS-T
           PERFORM UNTIL FUNCTION CURRENT-DATE (1:14) NOT = WS-T
               CONTINUE
           END-PERFORM
           MOVE FUNCTION WHEN-COMPILED TO WS-B
           IF WS-A = WS-B
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
