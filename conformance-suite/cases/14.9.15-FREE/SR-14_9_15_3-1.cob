      *>--- conformance-case
      *> id: SR-14_9_15_3-1
      *> rules: [SR-14.9.15.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.15.3 SR1 (FREE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 WORK-AREA PIC X(10) BASED.
       PROCEDURE DIVISION.
           ALLOCATE WORK-AREA RETURNING PTR
           IF PTR NOT = NULL
               DISPLAY "ALLOCATED"
           END-IF
           FREE PTR
           IF PTR = NULL
               DISPLAY "FREED"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           FREE PTR
           DISPLAY "DONE"
           STOP RUN.
