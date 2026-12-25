      *>--- conformance-case
      *> id: SR-14_9_5_3-3
      *> rules: [SR-14.9.5.3-3, 2014-SR-14.9.5.2-3,
      *>    2014-SR-8.3.1.1.1-p13, GR-14.9.5.4-1, SR-8.3.2.2-p13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR3 (CANCEL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.5.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROTO AS "SUBP" IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBPROTO.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROTO AS "SUBP".
       PROCEDURE DIVISION.
           CALL SUBPROTO
           CALL SUBPROTO
           CANCEL SUBPROTO
           CALL SUBPROTO
           STOP RUN.
       END PROGRAM MAINPG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT=" WS-CNT-E
           GOBACK.
       END PROGRAM SUBP.
