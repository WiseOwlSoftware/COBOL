      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-2-legal
      *> rules: [2002-SR-8.3.1.2.2.2-2, 2014-SR-8.3.1.2.2.2-1,
      *>    2014-SR-8.3.1.2.2.2-2, 2002-SR-8.3.1.2.2.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.2.2 SR2 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.8.4.1.1: "A relation condition shall contain at least one
      *> reference to an operand that is not a literal"; IF 1.5E2 > 0
      *> and IF -2.5E+1 < 0 break it; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC +999.
       01 W-B PIC +999.
       01 W-C PIC +9.99.
       01 W-Z PIC S9 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE W-A ROUNDED = 1.5E2
           COMPUTE W-B ROUNDED = -2.5E+1
           COMPUTE W-C ROUNDED = +2.5E-1
           DISPLAY W-A
           DISPLAY W-B
           DISPLAY W-C
           IF 1.5E2 > W-Z
               DISPLAY "UNSIGNED POSITIVE"
           ELSE
               DISPLAY "UNSIGNED NOT POSITIVE"
           END-IF
           IF -2.5E+1 < W-Z
               DISPLAY "SIGNED NEGATIVE"
           ELSE
               DISPLAY "SIGNED NOT NEGATIVE"
           END-IF
           STOP RUN.
