      *>--- conformance-case
      *> id: 2002-GR-14_8_14_3-2
      *> rules: [2002-GR-14.8.14.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.14.3 GR2 (FREE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREEMULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE 10 CHARACTERS RETURNING P1
           ALLOCATE 20 CHARACTERS RETURNING P2
           IF P1 NOT = NULL AND P2 NOT = NULL
               DISPLAY "ALLOCATED"
           END-IF
           FREE P1 P2
           IF P1 = NULL
               DISPLAY "P1 FREED"
           ELSE
               DISPLAY "P1 NOT FREED"
           END-IF
           IF P2 = NULL
               DISPLAY "P2 FREED"
           ELSE
               DISPLAY "P2 NOT FREED"
           END-IF
           STOP RUN.
