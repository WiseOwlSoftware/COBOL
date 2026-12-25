      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-5
      *> rules: [2002-GR-14.8.11.3-5, 2014-GR-14.9.11.3-5,
      *>    GR-14.9.12.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR5 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 2.
       01 B PIC 99 VALUE 10.
       01 C PIC 99 VALUE 0.
       01  A-E PIC Z9.
       01  C-E PIC Z9.
       01  B-E PIC Z9.
       PROCEDURE DIVISION.
           DIVIDE A INTO B GIVING A C
           MOVE A TO A-E
           DISPLAY A-E
           MOVE C TO C-E
           DISPLAY C-E
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
