      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-4
      *> rules: [2002-SR-8.3.1.1-4, 2014-SR-8.3.1.1-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 SR4 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUITE-COMPUTER PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY SUITE-COMPUTER
           STOP RUN.
