      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-5
      *> rules: [2002-GR-13.16.47.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR5 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SIGN IS LEADING SEPARATE CHARACTER.
          05 A PIC S9(3).
       01 H.
          05 B SAME AS A.
       PROCEDURE DIVISION.
           MOVE -12 TO B
           DISPLAY H
           STOP RUN.
