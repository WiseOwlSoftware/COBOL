      *>--- conformance-case
      *> id: pb7822_literal_exponent_inside_the_composite
      *> rules: [2002-SR-14.8.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7822. The control of
      *> pb7822_literal_exponent_past_the_composite: a 31-digit
      *> significand times 10 ** 30 is an integer of 31 digits, so
      *> with X the composite has 31 digits, and "enough places shall
      *> be carried so as not to lose any significant digits during
      *> execution" (2002 14.8.2.3 GR4). 1.25E-3 has 5 decimal
      *> places: with Y the composite has 5 + 5 = 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7822B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 1.
       01 Y PIC 9(5)V9(3) VALUE 2.
       01 YE PIC Z(4)9.9(3).
       PROCEDURE DIVISION.
       P0.
           ADD 1.234567890123456789012345678901E+30 TO X
           IF X = 1234567890123456789012345678902
               DISPLAY "X EXACT"
           ELSE
               DISPLAY "X " X
           END-IF
           ADD 1.25E-3 TO Y
           MOVE Y TO YE
           DISPLAY YE
           STOP RUN.
