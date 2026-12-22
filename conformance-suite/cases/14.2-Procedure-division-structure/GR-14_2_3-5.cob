      *>--- conformance-case
      *> id: GR-14_2_3-5
      *> rules: [GR-14.2.3-5, 2014-GR-14.2.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR5 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9(3) VALUE 5.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-A WS-N
           DISPLAY WS-A
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC X(5).
       01 LK-N PIC 9(3).
       PROCEDURE DIVISION USING LK-A LK-N.
           DISPLAY LK-A
           MOVE "VWXYZ" TO LK-A
           ADD 10 TO LK-N
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
