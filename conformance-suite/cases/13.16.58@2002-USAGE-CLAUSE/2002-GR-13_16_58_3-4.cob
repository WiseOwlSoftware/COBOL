      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-4
      *> rules: [2002-GR-13.16.58.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR4 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B4 PIC 9(4) USAGE BINARY.
       01 B9 PIC 9(9) USAGE BINARY.
       01 B18 PIC 9(18) USAGE BINARY.
       PROCEDURE DIVISION.
           MOVE 9999 TO B4
           MOVE 999999999 TO B9
           ADD 999999999999999998 1 GIVING B18
           DISPLAY B4
           DISPLAY B9
           DISPLAY B18
           STOP RUN.
