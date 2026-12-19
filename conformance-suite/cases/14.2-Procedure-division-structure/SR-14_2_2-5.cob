      *>--- conformance-case
      *> id: SR-14_2_2-5
      *> rules: [SR-14.2.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR5 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 0 TO WS-R
           CALL "SUBP" RETURNING WS-R
           DISPLAY WS-R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(4).
       01 RES-X REDEFINES RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "0042" TO RES-X
           DISPLAY RES
           ADD 1 TO RES
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
