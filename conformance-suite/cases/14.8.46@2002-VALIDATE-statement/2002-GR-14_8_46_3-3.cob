      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-3
      *> rules: [2002-GR-14.8.46.3-3, 2014-GR-14.9.46.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11, 2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR3 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3RES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-A.
           05  A-NUM PIC 99.
       01  IN-B.
           05  B-NUM PIC 99 DESTINATION OUT-B.
       01  OUT-B PIC 99 VALUE 0.
       01  CNT   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D-PARA.
           ADD 1 TO CNT
           DISPLAY "USE " CNT
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "X1" TO IN-A
           MOVE "42" TO IN-B
           VALIDATE IN-A IN-B
           DISPLAY "OUT-B " OUT-B
           DISPLAY "AFTER " CNT
           STOP RUN.
