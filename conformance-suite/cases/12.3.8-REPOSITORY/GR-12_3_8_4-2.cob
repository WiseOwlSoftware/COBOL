      *>--- conformance-case
      *> id: GR-12_3_8_4-2
      *> rules: [GR-12.3.8.4-2, GR-8.3.2.2.22-p1, GR-12.3.8.4-10,
      *>    SR-12.3.8.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR2 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM MYSUB AS "SUBPROG".
       PROCEDURE DIVISION.
           DISPLAY "BEFORE CALL"
           CALL MYSUB
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
