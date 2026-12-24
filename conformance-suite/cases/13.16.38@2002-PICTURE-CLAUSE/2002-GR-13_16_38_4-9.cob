      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-9
      *> rules: [2002-GR-13.16.38.4-9]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR9 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC  PIC 9(4)V99 VALUE 1234.56.
       01  WS-ED   PIC $ZZZ9.99 LOCALE SIZE 30.
       PROCEDURE DIVISION.
           MOVE WS-SRC TO WS-ED
           IF WS-ED NOT = SPACES
               DISPLAY "EDITED"
           ELSE
               DISPLAY "BLANK"
           END-IF
           STOP RUN.
