      *>--- conformance-case
      *> id: SR-7_3_21_3-1
      *> rules: [SR-7.3.21.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.21.3 SR1 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 7.
       01 WS-B PIC 9(2) VALUE 5.
       01 WS-C PIC 9(2) VALUE 0.
       01  WS-C-E PIC Z9.
       PROCEDURE DIVISION.
           ADD WS-A TO WS-B GIVING WS-C
           MOVE WS-C TO WS-C-E
           DISPLAY "SUM=" WS-C-E
           DISPLAY "PROPAGATE OUTSIDE UNIT OK"
           STOP RUN.
       END PROGRAM PROPDIR.
