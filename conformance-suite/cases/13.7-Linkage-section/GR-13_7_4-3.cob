      *>--- conformance-case
      *> id: GR-13_7_4-3
      *> rules: [GR-13.7.4-3, 2014-GR-13.7.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.7.4 GR3 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 41.
       01 WS-RES PIC 9(3) VALUE 0.
       01  WS-RES-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-VAL WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY "MAIN GETS " WS-RES-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-VAL-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(3).
       01 LK-RES PIC 9(3).
       PROCEDURE DIVISION USING LK-VAL LK-RES.
           MOVE LK-VAL TO LK-VAL-E
           DISPLAY "SUB SEES " LK-VAL-E
           ADD 1 TO LK-VAL GIVING LK-RES
           GOBACK.
       END PROGRAM SUBPROG.
