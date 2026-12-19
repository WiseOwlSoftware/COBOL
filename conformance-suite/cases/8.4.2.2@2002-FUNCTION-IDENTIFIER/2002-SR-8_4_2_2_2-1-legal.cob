      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-1-legal
      *> rules: [2002-SR-8.4.2.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR1 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNSEND.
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
           DISPLAY FUNCTION LOWER-CASE("ABC")
           STOP RUN.
