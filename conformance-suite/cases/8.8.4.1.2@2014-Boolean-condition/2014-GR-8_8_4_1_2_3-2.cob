      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_2_3-2
      *> rules: [2014-GR-8.8.4.1.2.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.2.3 GR2 (Boolean condition). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1 VALUE B"1".
       01  B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NOT B0 B-OR B1
               DISPLAY "N1 T"
           ELSE
               DISPLAY "N1 F"
           END-IF
           IF NOT B1 B-AND B0
               DISPLAY "N2 T"
           ELSE
               DISPLAY "N2 F"
           END-IF
           GOBACK.
       END PROGRAM D17.
