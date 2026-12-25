      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-4
      *> rules: [2002-GR-13.16.60.3-4, 2014-GR-13.18.62.3-4,
      *>    2014-SR-13.18.62.2-1, 2014-FMT-13.18.62.1,
      *>    2002-FMT-13.16.60.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR4 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OKCODE PIC X(4) VALUE "OK1".
       01 WS-REC.
          05 WS-NUM PIC 9(3).
       01 WS-FLAGS.
          05 WS-FLAG PIC X(5)
             VALIDATE-STATUS IS "BAD" WHEN ERROR ON FORMAT
             FOR WS-NUM.
          05 WS-FLAG2 PIC X(5)
             VALIDATE-STATUS IS WS-OKCODE WHEN NO ERROR ON FORMAT
             FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-FLAGS
           MOVE 123 TO WS-NUM
           MOVE "OK2" TO WS-OKCODE
           VALIDATE WS-REC
           DISPLAY "[" WS-FLAG2 "]"
           MOVE SPACES TO WS-FLAGS
           MOVE "ABC" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "[" WS-FLAG "]"
           STOP RUN.
