      *>--- conformance-case
      *> id: 2014-GR-8_4_2_3_3-2
      *> rules: [2014-GR-8.4.2.3.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.3.3 GR2 (Reference-modification). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9GR2V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V  PIC 9(3)V99 VALUE 123.45.
       01 P  PIC 9(3)PP VALUE 12300.
       01 S  PIC S9(3) VALUE -123.
       01 S2 REDEFINES S PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "V=[" V(3:3) "]"
           DISPLAY "P=[" P(1:) "]"
           IF S(3:1) = S2(3:1)
              DISPLAY "S=SAME"
           ELSE
              DISPLAY "S=OTHER"
           END-IF
           MOVE "7" TO V(5:1)
           DISPLAY "W=[" V(1:) "]"
           STOP RUN.
