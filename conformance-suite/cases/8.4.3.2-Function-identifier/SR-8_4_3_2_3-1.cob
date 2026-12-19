      *>--- conformance-case
      *> id: SR-8_4_3_2_3-1
      *> rules: [SR-8.4.3.2.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR1 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNIDRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5).
       01 WS-NUM  PIC 9(3).
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("hello") TO WS-TEXT
           DISPLAY WS-TEXT
           COMPUTE WS-NUM = FUNCTION MAX(3 17 9) + 1
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
