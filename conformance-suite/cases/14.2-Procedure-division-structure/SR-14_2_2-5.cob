      *>--- conformance-case
      *> id: SR-14_2_2-5
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR5 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The returning item of SUBQ is a "level 77 entry in the linkage
      *> section".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4).
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-R
           CALL "SUBP" RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           CALL "SUBQ" RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RES-E PIC ZZZ9.
       LINKAGE SECTION.
       01 RES PIC 9(4).
       01 RES-X REDEFINES RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "0042" TO RES-X
           MOVE RES TO RES-E
           DISPLAY RES-E
           ADD 1 TO RES
           GOBACK.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQ.
       DATA DIVISION.
       LINKAGE SECTION.
       77 RQ PIC 9(4).
       PROCEDURE DIVISION RETURNING RQ.
           MOVE 77 TO RQ
           GOBACK.
       END PROGRAM SUBQ.
       END PROGRAM MAINP.
