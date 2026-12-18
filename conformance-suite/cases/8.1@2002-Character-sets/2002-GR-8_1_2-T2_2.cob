      *>--- conformance-case
      *> id: 2002-GR-8_1_2-T2_2
      *> rules: [2002-GR-8.1.2-T2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           DISPLAY N1
           COMPUTE M2 = N1 - 0987654321
           DISPLAY M2
           STOP RUN.
