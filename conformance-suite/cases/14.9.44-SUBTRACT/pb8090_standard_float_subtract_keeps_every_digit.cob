      *>--- conformance-case
      *> id: pb8090_standard_float_subtract_keeps_every_digit
      *> rules: [GR-14.9.44.4-4, 2014-GR-14.9.40.3-4,
      *>    2014-GR-14.9.40.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> 14.9.44.4 GR4 (2014: 14.9.40.3 GR4): "When native
      *> arithmetic is in effect and none of the operands is
      *> described with usage binary-char, binary-short, binary-long,
      *> binary-double, float-short, float-long, or float-extended,
      *> enough places shall be carried so as not to lose significant
      *> digits during execution." FLOAT-BINARY-32 and
      *> FLOAT-BINARY-64 are not in the list, so every difference
      *> below is exact. In binary64 10**30 + 1 is
      *> 1000000000000000019884624838656.
      *> FROM, GIV, LIST, S32  10**30 + 1 less 1, 1, 3 and 1.
      *> CORR   each pair is a separate SUBTRACT (GR5).
      *> TRUNC  10**30 + 1 - 2**-40 is below 10**30 + 1: truncated,
      *>        it is 10**30. A difference rounded to 34 digits is
      *>        10**30 + 1.
      *> NEAR   the same difference ROUNDED is 10**30 + 1.
      *> SMALL  the subtrahend is a FLOAT-BINARY-64 value next to
      *>        10**-300: 1 less it, truncated at 17 places, is
      *>        0.99999999999999999.
      *> MIN    a FLOAT-BINARY-64 minuend, 2**100, less 1: all 31
      *>        digits of 1267650600228229401496703205375.
      *> NEG    1 - (10**30 + 1) is -10**30, too large for S9(30):
      *>        the size error condition, the receiver unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8090B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64 VALUE 1.
       01 S USAGE FLOAT-BINARY-32 VALUE 1.
       01 TINY USAGE FLOAT-BINARY-64
          VALUE 9.094947017729282379150390625E-13.
       01 LEAST USAGE FLOAT-BINARY-64 VALUE 1.0E-300.
       01 M USAGE FLOAT-BINARY-64.
       01 X PIC 9(31).
       01 Y PIC 9(31) VALUE 1000000000000000000000000000001.
       01 R PIC 9(31).
       01 T PIC S9(30) VALUE -5.
       01 E PIC Z(30)9.
       01 V PIC 9V9(17).
       01 VE PIC 9.9(17).
       01 TE PIC -(30)9.
       01 G1.
          05 A USAGE FLOAT-BINARY-64 VALUE 1.
          05 B USAGE FLOAT-BINARY-32 VALUE 2.
       01 G2.
          05 A PIC 9(31) VALUE 1000000000000000000000000000001.
          05 B PIC 9(31) VALUE 1000000000000000000000000000001.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE Y TO X
           SUBTRACT F FROM X
           MOVE X TO E DISPLAY "FROM  " E
           SUBTRACT F FROM Y GIVING R
           MOVE R TO E DISPLAY "GIV   " E
           SUBTRACT F S 1 FROM Y GIVING R
           MOVE R TO E DISPLAY "LIST  " E
           MOVE Y TO X
           SUBTRACT S FROM X
           MOVE X TO E DISPLAY "S32   " E
           SUBTRACT CORRESPONDING G1 FROM G2
           MOVE A OF G2 TO E DISPLAY "CORR  " E
           MOVE B OF G2 TO E DISPLAY "CORR  " E
           MOVE Y TO X
           SUBTRACT TINY FROM X
           MOVE X TO E DISPLAY "TRUNC " E
           SUBTRACT TINY FROM Y GIVING R ROUNDED
           MOVE R TO E DISPLAY "NEAR  " E
           MOVE 1 TO V
           SUBTRACT LEAST FROM V
           MOVE V TO VE DISPLAY "SMALL " VE
           COMPUTE M = 2 ** 100
           SUBTRACT 1 FROM M GIVING R
           MOVE R TO E DISPLAY "MIN   " E
           SUBTRACT Y FROM F GIVING T
              ON SIZE ERROR DISPLAY "NEG   SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "NEG   STORED"
           END-SUBTRACT
           MOVE T TO TE DISPLAY "NEG   " TE
           STOP RUN.
