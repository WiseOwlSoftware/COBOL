      *>--- conformance-case
      *> id: 2002-GR-8_1_2-T2_2
      *> rules: [2002-GR-8.1.2-T2.2, 2014-GR-8.1.2-p2,
      *>    2014-GR-8.1.2-T2.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2 Table 2 row 2 (Character sets). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIGITS09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(10) VALUE 1234567890.
       01 M2 PIC 9(10).
       01  N1-E PIC ZZZZZZZZZ9.
       01  M2-E PIC ZZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE N1 TO N1-E
           DISPLAY N1-E
           COMPUTE M2 = N1 - 0987654321
           MOVE M2 TO M2-E
           DISPLAY M2-E
           STOP RUN.
