      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-1
      *> rules: [2002-GR-14.8.11.3-1, 2014-GR-14.9.11.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR1 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.11.3 GR1: under standard arithmetic the quotient is
      *> (dividend / divisor) - 2/3 truncated to 32 significant digits
      *> (§2002:8.8.1.3.5), rounded to 31 digits on the store without
      *> ROUNDED (§2002:8.8.1.3.1.3 rule 3): .666...6667. Native
      *> arithmetic truncates at the receiver: .666...6666.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVQSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC V9(31).
       01 QE PIC .9(31).
       01 D2 PIC 9 VALUE 2.
       01 D3 PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DIVIDE 3 INTO 2 GIVING Q
           MOVE Q TO QE
           DISPLAY "F2 " QE
           MOVE 0 TO Q
           DIVIDE D2 BY D3 GIVING Q
           MOVE Q TO QE
           DISPLAY "F3 " QE
           STOP RUN.
