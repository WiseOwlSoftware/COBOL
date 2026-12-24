      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-p1-2
      *> rules: [2002-GR-14.5.12.1.3-p1, 2014-GR-14.9.39.3-8,
      *>    2014-GR-14.6.12.1.3-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.3 p1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       DECL-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE SPACES TO TGT
           STRING "ABCDE" DELIMITED BY SIZE INTO TGT
               NOT ON OVERFLOW DISPLAY "NOT-OVF"
           END-STRING
           DISPLAY "1:" TGT
           MOVE SPACES TO TGT
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           STRING "ABCDE" DELIMITED BY SIZE INTO TGT
               NOT ON OVERFLOW DISPLAY "NOT-OVF"
           END-STRING
           DISPLAY "2:" TGT
           STOP RUN.
