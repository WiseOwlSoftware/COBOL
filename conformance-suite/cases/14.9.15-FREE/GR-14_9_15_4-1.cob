      *>--- conformance-case
      *> id: GR-14_9_15_4-1
      *> rules: [GR-14.9.15.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.15.4 GR1 (FREE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE 10 CHARACTERS RETURNING PTR
           FREE PTR
           IF PTR = NULL
               DISPLAY "FREED NULL"
           ELSE
               DISPLAY "FREED NOT NULL"
           END-IF
           FREE PTR
           IF PTR = NULL
               DISPLAY "STILL NULL"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
