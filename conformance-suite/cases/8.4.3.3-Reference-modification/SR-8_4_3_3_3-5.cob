      *>--- conformance-case
      *> id: SR-8_4_3_3_3-5
      *> rules: [SR-8.4.3.3.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.3.3 SR5 (Reference-modification). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-B PIC X(5) VALUE SPACES.
       01 WS-N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           MOVE WS-A(WS-N:4) TO WS-B
           DISPLAY "[" WS-B "]"
           DISPLAY WS-A(5:)
           MOVE "XY" TO WS-A(1:2)
           DISPLAY WS-A
           IF WS-A(3:2) = "CD"
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NOMATCH"
           END-IF
           STOP RUN.
