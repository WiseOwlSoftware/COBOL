      *>--- conformance-case
      *> id: SR-13_18_63_3-9
      *> rules: [SR-13.18.63.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR9 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 WS-N PIC 9 VALUE 5.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           SET PP TO NULL
           IF PP = NULL
              DISPLAY "PP NULL"
           ELSE
              DISPLAY "PP NOT NULL"
           END-IF
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
