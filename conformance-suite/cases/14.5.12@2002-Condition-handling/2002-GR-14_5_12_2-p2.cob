      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-p2
      *> rules: [2002-GR-14.5.12.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 p2 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INCOMPAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO G.
           MOVE 123 TO N.
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.
       END PROGRAM INCOMPAT.
