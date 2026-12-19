      *>--- conformance-case
      *> id: SR-13_7_3-1
      *> rules: [SR-13.7.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR1 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 5.
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "IN MAIN " WS-NUM-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-NUM-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           ADD 10 TO LK-NUM
           MOVE LK-NUM TO LK-NUM-E
           DISPLAY "IN SUB " LK-NUM-E
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
