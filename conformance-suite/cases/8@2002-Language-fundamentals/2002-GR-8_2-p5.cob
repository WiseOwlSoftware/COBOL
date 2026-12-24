      *>--- conformance-case
      *> id: 2002-GR-8_2-p5
      *> rules: [2002-GR-8.2-p5]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p5 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE     PIC X(8) VALUE "20240115".
       01  WS-BEFORE   PIC X(40).
       01  WS-AFTER    PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-BEFORE.
           SET LOCALE LC_ALL TO USER-DEFAULT.
           MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-AFTER.
           IF WS-BEFORE = WS-AFTER
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF.
           STOP RUN.
