      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p1
      *> rules: [2002-GR-8.6.2-p1, 2014-GR-8.6.2-p2, 2014-GR-8.6.2-p1,
      *>    2002-GR-8.6.2-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.2 p1 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-REC EXTERNAL.
          05 EXT-VAL PIC X(5).
       01 INT-REC PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           MOVE "SHARE" TO EXT-VAL
           CALL "SUBP"
           DISPLAY EXT-VAL
           DISPLAY INT-REC
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-REC EXTERNAL.
          05 EXT-VAL PIC X(5).
       01 INT-REC PIC X(5) VALUE "OTHER".
       PROCEDURE DIVISION.
           DISPLAY EXT-VAL
           DISPLAY INT-REC
           MOVE "AGAIN" TO EXT-VAL
           MOVE "XXXXX" TO INT-REC
           EXIT PROGRAM.
       END PROGRAM SUBP.
