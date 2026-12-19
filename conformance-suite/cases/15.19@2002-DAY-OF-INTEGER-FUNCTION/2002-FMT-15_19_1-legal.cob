      *>--- conformance-case
      *> id: 2002-FMT-15_19_1-legal
      *> rules: [2002-FMT-15.19.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.19.1 (DAY-OF-INTEGER function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(7).
       01 WS-N PIC 9(4) VALUE 366.
       01  WS-D-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-D = FUNCTION DAY-OF-INTEGER ( 1 )
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           COMPUTE WS-D = FUNCTION DAY-OF-INTEGER ( 365 )
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           COMPUTE WS-D = FUNCTION DAY-OF-INTEGER ( WS-N )
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
