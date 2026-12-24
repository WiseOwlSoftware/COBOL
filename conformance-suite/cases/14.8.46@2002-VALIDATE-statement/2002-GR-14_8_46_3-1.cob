      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-1
      *> rules: [2002-GR-14.8.46.3-1, 2014-GR-14.9.46.3-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR1 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-NAME PIC N(3).
       01 D-NUM  PIC 9(2).
       01 IN-REC GROUP-USAGE NATIONAL.
          05 IN-NAME PIC N(3) DESTINATION D-NAME.
          05 IN-NUM  PIC 9(2) USAGE NATIONAL DESTINATION D-NUM.
       PROCEDURE DIVISION.
           MOVE N"ABC" TO IN-NAME
           MOVE 42 TO IN-NUM
           MOVE N"XYZ" TO D-NAME
           MOVE ZERO TO D-NUM
           VALIDATE IN-REC
           IF D-NAME = N"ABC"
              DISPLAY "NAME DISTRIBUTED"
           ELSE
              DISPLAY "NAME NOT DISTRIBUTED"
           END-IF
           IF D-NUM = 42
              DISPLAY "NUM DISTRIBUTED"
           ELSE
              DISPLAY "NUM NOT DISTRIBUTED"
           END-IF
           STOP RUN.
