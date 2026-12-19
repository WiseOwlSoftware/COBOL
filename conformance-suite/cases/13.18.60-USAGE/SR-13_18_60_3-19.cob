      *>--- conformance-case
      *> id: SR-13_18_60_3-19
      *> rules: [SR-13.18.60.3-19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR19 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-T TYPEDEF USAGE PROGRAM-POINTER TO SUBP.
       01 PP TYPE PP-T.
       PROCEDURE DIVISION.
           SET PP TO NULL
           IF PP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
