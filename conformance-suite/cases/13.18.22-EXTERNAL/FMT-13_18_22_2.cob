      *>--- conformance-case
      *> id: FMT-13_18_22_2
      *> rules: [FMT-13.18.22.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.22.2 (EXTERNAL clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-A PIC X(5) IS EXTERNAL AS "SHRD1".
       PROCEDURE DIVISION.
           MOVE "AAAAA" TO ITEM-A
           CALL "SUBPROG"
           DISPLAY ITEM-A
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-B PIC X(5) IS EXTERNAL AS "SHRD1".
       PROCEDURE DIVISION.
           DISPLAY ITEM-B
           MOVE "BBBBB" TO ITEM-B
           GOBACK.
       END PROGRAM SUBPROG.
