      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-7
      *> rules: [2002-GR-14.8.11.3-7, 2014-GR-14.9.11.3-7, 2002-GR-14.8.11.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR7 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> remainder is the result of (dividend - (subsidiary-quotient *
      *> divisor)), with the subsidiary quotient truncated to
      *> identifier-3's digits: 30-4*7=2, 10-3.3*3=0.1, -30-(-4*7)=-2;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q1 PIC 99.
       01 R1 PIC 99.
       01 Q2 PIC 9V9.
       01 R2 PIC 9V99.
       01 Q3 PIC S9.
       01 R3 PIC S9.
       01 Q1-E PIC 99.9.
       01 R1-E PIC 99.9.
       01 Q2-E PIC 9.9.
       01 R2-E PIC 9.99.
       01 Q3-E PIC -9.
       01 R3-E PIC -9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE 7 INTO 30 GIVING Q1 REMAINDER R1
           MOVE Q1 TO Q1-E
           MOVE R1 TO R1-E
           DISPLAY Q1-E
           DISPLAY R1-E
           DIVIDE 3 INTO 10 GIVING Q2 REMAINDER R2
           MOVE Q2 TO Q2-E
           MOVE R2 TO R2-E
           DISPLAY Q2-E
           DISPLAY R2-E
           DIVIDE 7 INTO -30 GIVING Q3 REMAINDER R3
           MOVE Q3 TO Q3-E
           MOVE R3 TO R3-E
           DISPLAY Q3-E
           DISPLAY R3-E
           STOP RUN.
