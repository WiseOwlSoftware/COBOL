*>--- conformance-case
*> id: pb156_float_literal_exact_native
*> rules: [2014-GR-11.9.9.2-1, SR-8.3.3.3.3-3, GR-8.3.3.3.3-5, GR-14.9.2.4-4,
*>    GR-14.9.44.4-4, DOC-A.1-82, GR-11.9.11.2-1, 2014-DOC-A.1-75,
*>    2014-GR-14.9.40.3-4, 2014-GR-8.3.1.2.2.2-5, 2014-GR-14.9.2.3-4]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB156 - the value of a floating-point literal is "the algebraic product of the value of its significand and the
      *> quantity derived by raising ten to the power of the exponent" (§2023:8.3.3.3.3 rule 5, §2014:8.3.1.2.2.2 rule 5).
      *> ADD and SUBTRACT, native arithmetic: "When native arithmetic is in effect and none of the operands is described with
      *> usage binary-char, binary-short, binary-long, binary-double, float-short, float-long, or float-extended, enough places
      *> shall be carried so as not to lose any significant digits during execution" (§2023:14.9.2.4 GR4; §2023:14.9.44.4 GR4 the
      *> same for SUBTRACT). A literal is not described with a usage, so 12345678901234567890 + 1.0E+0 keeps its 20 digits, as
      *> with the fixed-point literal 1.0. The other statements leave the digits carried to the implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB156FLX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 9(20) VALUE 12345678901234567890.
       01 W2 PIC 9(20) VALUE 12345678901234567890.
       01 S1 PIC 9(20) VALUE 12345678901234567890.
       01 S2 PIC 9(20) VALUE 12345678901234567890.
       01 G1 PIC 9(20).
       01 P1 PIC 9V9(9).
       01 P2 PIC 9V9(9).
       01 X1 PIC 9(4) VALUE 5.
       01 A18 PIC 9(18) VALUE 999999999999999999.
       01 B18 PIC 9(18) VALUE 999999999999999999.
01  W1-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  W2-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  S1-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  S2-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  G1-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  P1-E PIC Z9.999999999.
01  P2-E PIC Z9.999999999.
       PROCEDURE DIVISION.
      *> 14.9.2.4 GR4 - ADD format 1, and the same value written without an exponent.
           ADD 1.0E+0 TO W1
           ADD 1.0 TO W2
           MOVE W1 TO W1-E
           DISPLAY "ADD-E =" W1-E
           MOVE W2 TO W2-E
           DISPLAY "ADD-F =" W2-E.
      *> 14.9.44.4 GR4 - the SUBTRACT twin.
           SUBTRACT 1.0E+0 FROM S1
           SUBTRACT 1.0 FROM S2
           MOVE S1 TO S1-E
           DISPLAY "SUB-E =" S1-E
           MOVE S2 TO S2-E
           DISPLAY "SUB-F =" S2-E.
      *> 14.9.2.4 GR2 - the GIVING format carries the same rule.
           ADD 1.0E+0 TO 12345678901234567890 GIVING G1
           MOVE G1 TO G1-E
           DISPLAY "GIV-E =" G1-E.
      *> The square root of two, whichever way the exponent 0.5 is written: nine places, truncated from 1.41421356237.
           COMPUTE P1 = 2 ** 0.5E+0
           COMPUTE P2 = 2 ** 0.5
           MOVE P1 TO P1-E
           DISPLAY "POW-E =" P1-E
           MOVE P2 TO P2-E
           DISPLAY "POW-F =" P2-E.
      *> A sum with a floating-point zero is the other operand.
           IF A18 * B18 + 0.0E+0 = A18 * B18
             DISPLAY "LANE  =EQ"
           ELSE
             DISPLAY "LANE  =NE"
           END-IF.
           IF A18 * B18 + 0.0 = A18 * B18
             DISPLAY "LANEF =EQ"
           ELSE
             DISPLAY "LANEF =NE"
           END-IF.
      *> A literal with a positive exponent is larger than a small integer.
           IF 1.0E+30 > X1
             DISPLAY "REL   =BIG"
           ELSE
             DISPLAY "REL   =SMALL"
           END-IF.
           STOP RUN.
