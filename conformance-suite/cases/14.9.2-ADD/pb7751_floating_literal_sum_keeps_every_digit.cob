      *>--- conformance-case
      *> id: pb7751_floating_literal_sum_keeps_every_digit
      *> rules: [GR-14.9.2.4-4, GR-14.9.44.4-4, 2014-GR-14.9.2.3-4,
      *>    2014-GR-14.9.40.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7751 - ADD and SUBTRACT under native arithmetic,
      *> no operand with a native usage: "enough places shall be
      *> carried so as not to lose any significant digits during
      *> execution" (14.9.2.4 GR4; 14.9.44.4 GR4). A floating-point
      *> literal has no usage. Each result needs more than 34
      *> digits, and one rounded to 34 is a whole number:
      *>   100000000000000 + 0.999... (30 nines), 45 digits;
      *>   100000000000000 - 10**-100, 114 digits.
      *> The receiver keeps 16 fraction digits, by truncation. The
      *> last leg is the control: a sum of one whole unit. The
      *> literal is no part of the composite of operands (14.7.7
      *> SR2), which has 31 digits. COBOL-2002 counts it (14.6.6
      *> SR2a), so no such sum of more than 31 digits is legal there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7751A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9(15)V9(16) VALUE 100000000000000.
       01 QE PIC Z(14)9.9(16).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 0.999999999999999999999999999999E+0 TO Q
           MOVE Q TO QE
           DISPLAY "ADD-E " QE
           MOVE 100000000000000 TO Q
           SUBTRACT 1.0E-100 FROM Q
           MOVE Q TO QE
           DISPLAY "SUB-E " QE
           MOVE 100000000000000 TO Q
           ADD 1.0E+0 TO Q
           MOVE Q TO QE
           DISPLAY "ONE   " QE
           STOP RUN.
