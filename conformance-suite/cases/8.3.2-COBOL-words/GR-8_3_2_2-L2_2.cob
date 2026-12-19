      *>--- conformance-case
      *> id: GR-8_3_2_2-L2_2
      *> rules: [GR-8.3.2.2-L2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.2 GRL2.2 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "AAAAA" TO SHARED-ITEM
           CALL "SUBP"
           DISPLAY SHARED-ITEM
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY SHARED-ITEM
           MOVE "BBBBB" TO SHARED-ITEM
           GOBACK.
       END PROGRAM SUBP.
