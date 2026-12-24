      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-3
      *> rules: [2002-GR-13.16.29.3-3, 2014-GR-13.18.31.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.29.3 GR3 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC 99
             INVALID WHEN WS-A > WS-B.
          05 WS-B PIC 99.
       01 WS-S PIC X
          VALIDATE-STATUS IS "E"
          WHEN ERROR ON RELATION FOR WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 20 TO WS-A
           MOVE 10 TO WS-B
           MOVE SPACE TO WS-S
           VALIDATE WS-REC
           DISPLAY "T1[" WS-S "]"
           MOVE 05 TO WS-A
           MOVE 10 TO WS-B
           MOVE SPACE TO WS-S
           VALIDATE WS-REC
           DISPLAY "T2[" WS-S "]"
           STOP RUN.
