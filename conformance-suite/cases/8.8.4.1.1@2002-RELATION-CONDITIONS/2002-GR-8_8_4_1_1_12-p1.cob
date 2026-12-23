      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_12-p1
      *> rules: [2002-GR-8.8.4.1.1.12-p1, 2014-GR-8.8.4.1.1.12-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.12 p1 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF X.
           SET P2 TO ADDRESS OF X.
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF.
           STOP RUN.
