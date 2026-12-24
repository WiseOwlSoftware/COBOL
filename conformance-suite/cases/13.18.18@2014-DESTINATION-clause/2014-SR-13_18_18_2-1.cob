      *>--- conformance-case
      *> id: 2014-SR-13_18_18_2-1
      *> rules: [2014-SR-13.18.18.2-1]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.18.2 SR1 (DESTINATION clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q.
          05 Q1.
             10 F PIC 9 DESTINATION OUT-1.
          05 Q2.
             10 F PIC 9 DESTINATION OUT-2.
       01 OUT-1  PIC X VALUE "0".
       01 OUT-2  PIC X VALUE "0".
       PROCEDURE DIVISION.
           MOVE "78" TO Q
           VALIDATE Q
           DISPLAY "[" OUT-1 "][" OUT-2 "]"
           STOP RUN.
