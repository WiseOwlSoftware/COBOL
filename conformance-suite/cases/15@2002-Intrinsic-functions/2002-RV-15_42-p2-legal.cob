      *>--- conformance-case
      *> id: 2002-RV-15_42-p2-legal
      *> rules: [2002-RV-15.42-p2, 2014-RV-15.49-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.42 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTM42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T     PIC X(80).
       01 WS-C     PIC X(1).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME("120000") TO WS-T
           IF WS-T = FUNCTION LOCALE-TIME("120000")
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "UNEQUAL"
           END-IF
           MOVE FUNCTION LOCALE-TIME("120000")(1:1) TO WS-C
           IF WS-C = WS-T(1:1)
              DISPLAY "REFMOD OK"
           ELSE
              DISPLAY "REFMOD BAD"
           END-IF
           STOP RUN.
