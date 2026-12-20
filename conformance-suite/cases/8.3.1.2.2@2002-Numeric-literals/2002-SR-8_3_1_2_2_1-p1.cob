      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_1-p1
      *> rules: [2002-SR-8.3.1.2.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2.1 p1 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NUMLIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N PIC 9(31).
       01  N-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ9.
000600 PROCEDURE DIVISION.
000700     MOVE 1234567890123456789012345678901 TO N
           MOVE N TO N-E
000800     DISPLAY N-E
000900     STOP RUN.
