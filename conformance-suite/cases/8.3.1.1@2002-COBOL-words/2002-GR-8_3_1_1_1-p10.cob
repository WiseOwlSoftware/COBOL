      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p10
      *> rules: [2002-GR-8.3.1.1.1-p10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p10 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO EXT-ITEM
           CALL "SUBP"
           DISPLAY EXT-ITEM
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY EXT-ITEM
           MOVE "WORLD" TO EXT-ITEM
           GOBACK.
       END PROGRAM SUBP.
