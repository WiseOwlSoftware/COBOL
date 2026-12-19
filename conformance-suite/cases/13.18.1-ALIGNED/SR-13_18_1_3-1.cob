      *>--- conformance-case
      *> id: SR-13_18_1_3-1
      *> rules: [SR-13.18.1.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.1.3 SR1 (ALIGNED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  B1  PIC 1(4) USAGE BIT.
           05  B2  PIC 1(8) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
           MOVE B"1010" TO B1
           MOVE B"11001100" TO B2
           IF B2 = B"11001100"
               DISPLAY "B2 OK"
           ELSE
               DISPLAY "B2 BAD"
           END-IF
           IF B1 = B"1010"
               DISPLAY "B1 OK"
           ELSE
               DISPLAY "B1 BAD"
           END-IF
           STOP RUN.
