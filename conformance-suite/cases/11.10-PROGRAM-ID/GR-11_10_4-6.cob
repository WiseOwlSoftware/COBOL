      *>--- conformance-case
      *> id: GR-11_10_4-6
      *> rules: [GR-11.10.4-6, 2014-GR-11.10.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.10.4 GR6 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.10.4 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO-SUB AS "REALSUB" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-X PIC 9.
       PROCEDURE DIVISION USING LS-X.
       END PROGRAM PROTO-SUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO-SUB AS "REALSUB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 1.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
           CALL PROTO-SUB USING WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY "RESULT " WS-X-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REAL-SUB AS "REALSUB".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-X PIC 9.
       PROCEDURE DIVISION USING LS-X.
           DISPLAY "IN REALSUB"
           MOVE 7 TO LS-X
           GOBACK.
       END PROGRAM REAL-SUB.
