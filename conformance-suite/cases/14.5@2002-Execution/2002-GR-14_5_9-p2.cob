      *>--- conformance-case
      *> id: 2002-GR-14_5_9-p2
      *> rules: [2002-GR-14.5.9-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.9 p2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-A(1:3) TO WS-A(4:3)
           DISPLAY WS-A
           MOVE WS-A(5:1) TO WS-A(1:1)
           DISPLAY WS-A
           STOP RUN.
