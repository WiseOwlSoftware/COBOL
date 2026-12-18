      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-18
      *> rules: [2002-GR-14.8.10.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR18 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR18W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC X(31).
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "ABC".
          05 LINE 1 COLUMN 2 VALUE "XY".
       PROCEDURE DIVISION.
           DISPLAY SCR
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           IF WS-STAT = "EC-SCREEN-FIELD-OVERLAP"
               DISPLAY "UNSUCCESSFUL"
           ELSE
               DISPLAY "SUCCESSFUL"
           END-IF
           STOP RUN.
