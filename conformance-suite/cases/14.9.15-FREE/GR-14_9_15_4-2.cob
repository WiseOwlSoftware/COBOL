      *>--- conformance-case
      *> id: GR-14_9_15_4-2
      *> rules: [GR-14.9.15.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.15.4 GR2 (FREE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREEMULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE 10 CHARACTERS RETURNING P1
           ALLOCATE 20 CHARACTERS RETURNING P2
           IF P1 NOT = NULL AND P2 NOT = NULL
              DISPLAY "ALLOCATED"
           END-IF
           FREE P1 P2
           IF P1 = NULL
              DISPLAY "P1 NULL"
           ELSE
              DISPLAY "P1 NOT NULL"
           END-IF
           IF P2 = NULL
              DISPLAY "P2 NULL"
           ELSE
              DISPLAY "P2 NOT NULL"
           END-IF
           STOP RUN.
