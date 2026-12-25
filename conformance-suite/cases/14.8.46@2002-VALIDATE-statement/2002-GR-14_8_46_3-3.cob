      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-3
      *> rules: [2002-GR-14.8.46.3-3, 2014-GR-14.9.46.3-3,
      *>    GR-14.9.50.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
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
       01  CNT-E PIC X.
       01  OUT-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "USE " CNT-E
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "X1" TO IN-A
           MOVE "42" TO IN-B
           VALIDATE IN-A IN-B
           MOVE OUT-B TO OUT-E
           DISPLAY "OUT-B " OUT-E
           MOVE CNT TO CNT-E
           DISPLAY "AFTER " CNT-E
           STOP RUN.
