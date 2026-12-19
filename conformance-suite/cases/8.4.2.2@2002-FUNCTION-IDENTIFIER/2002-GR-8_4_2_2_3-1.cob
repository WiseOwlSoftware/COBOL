      *>--- conformance-case
      *> id: 2002-GR-8_4_2_2_3-1
      *> rules: [2002-GR-8.4.2.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.3 GR1 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNIDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "abc".
       01 WS-N PIC 99.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE(WS-A)
           MOVE "xyz" TO WS-A
           DISPLAY FUNCTION UPPER-CASE(WS-A)
           COMPUTE WS-N = FUNCTION MAX(3 17 9)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION LENGTH(WS-A) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
