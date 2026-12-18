      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L2_1
      *> rules: [2002-GR-8.3.1.1.1-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 GRL2.1 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRL21MAIN.
       PROCEDURE DIVISION.
           DISPLAY "OUTER"
           CALL "GRL21SUB"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM GRL21MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRL21SUB.
       PROCEDURE DIVISION.
           DISPLAY "SUB"
           EXIT PROGRAM.
       END PROGRAM GRL21SUB.
