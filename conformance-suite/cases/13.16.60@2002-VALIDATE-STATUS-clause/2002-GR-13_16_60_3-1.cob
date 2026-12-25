      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-1
      *> rules: [2002-GR-13.16.60.3-1, 2014-GR-13.18.62.3-1,
      *>    GR-13.18.62.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR1 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-NUM      PIC 9(3).
       01  WS-STATUS       PIC X VALUE "N"
           VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START " WS-STATUS
           MOVE "ABC" TO WS-REC
           DISPLAY "MOVED " WS-STATUS
           VALIDATE WS-REC
           DISPLAY "VALID " WS-STATUS
           STOP RUN.
