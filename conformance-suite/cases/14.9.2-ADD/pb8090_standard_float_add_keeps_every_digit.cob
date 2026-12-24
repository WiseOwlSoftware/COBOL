      *>--- conformance-case
      *> id: pb8090_standard_float_add_keeps_every_digit
      *> rules: [GR-14.9.2.4-4, 2014-GR-14.9.2.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-14, A.3-17]
      *> source-format: fixed
      *>---
      *> 14.9.2.4 GR4 (2014: 14.9.2.3 GR4): "When native arithmetic
      *> is in effect and none of the operands is described with
      *> usage binary-char, binary-short, binary-long, binary-double,
      *> float-short, float-long, or float-extended, enough places
      *> shall be carried so as not to lose any significant digits
      *> during execution." FLOAT-BINARY-32 and FLOAT-BINARY-64 are
      *> not in the list, so every sum below is exact. In binary64
      *> 10**30 + 1 is 1000000000000000019884624838656.
      *> TO, GIV, LIST, S32  10**30 + 1 plus 1, 1, 3 and 1.
      *> TWO    two receivers, each its own sum.
      *> CORR   each pair is a separate ADD (GR5).
      *> TRUNC  10**30 + 1 + 2**-40 is no integer: without ROUNDED
      *>        the digits after the point are truncated.
      *> UP     the same sum, TOWARD-GREATER: one more.
      *> PROH   the same sum, PROHIBITED: the size error condition,
      *>        and the receiver is unchanged (14.7.4.3 GR7).
      *> FITS   10**31 - 1 + 2**-40 truncated is 10**31 - 1, which
      *>        the receiver holds: no size error.
      *> OVER   10**31 - 1 + 1 has 32 digits: the size error
      *>        condition, and the receiver is unchanged.
      *> BIN    2**53 + 1 + 1 into a FLOAT-BINARY-64 item is
      *>        2**53 + 2, which it holds exactly. A sum rounded to
      *>        binary64 at each step stays at 2**53.
      *> CUT    10**30 + 2 is no binary64 value; truncation gives
      *>        the one nearest it toward zero, and ROUNDED the
      *>        nearest one (14.7.4.3 GR4, GR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8090A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64 VALUE 1.
       01 S USAGE FLOAT-BINARY-32 VALUE 1.
       01 TINY USAGE FLOAT-BINARY-64
          VALUE 9.094947017729282379150390625E-13.
       01 G USAGE FLOAT-BINARY-64.
       01 X PIC 9(31).
       01 Y PIC 9(31).
       01 R PIC 9(31).
       01 E PIC Z(30)9.
       01 G1.
          05 A USAGE FLOAT-BINARY-64 VALUE 1.
          05 B USAGE FLOAT-BINARY-32 VALUE 2.
       01 G2.
          05 A PIC 9(31) VALUE 1000000000000000000000000000001.
          05 B PIC 9(31) VALUE 1000000000000000000000000000001.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1000000000000000000000000000001 TO X Y
           ADD F TO X
           MOVE X TO E DISPLAY "TO    " E
           ADD Y F GIVING R
           MOVE R TO E DISPLAY "GIV   " E
           ADD F S 1 Y GIVING R
           MOVE R TO E DISPLAY "LIST  " E
           MOVE Y TO X
           ADD S TO X
           MOVE X TO E DISPLAY "S32   " E
           MOVE Y TO X
           MOVE 1000000000000000000000000000005 TO R
           ADD F TO X R
           MOVE X TO E DISPLAY "TWO   " E
           MOVE R TO E DISPLAY "TWO   " E
           ADD CORRESPONDING G1 TO G2
           MOVE A OF G2 TO E DISPLAY "CORR  " E
           MOVE B OF G2 TO E DISPLAY "CORR  " E
           MOVE Y TO X
           ADD TINY TO X
           MOVE X TO E DISPLAY "TRUNC " E
           ADD TINY TO X ROUNDED MODE IS TOWARD-GREATER
           MOVE X TO E DISPLAY "UP    " E
           MOVE Y TO X
           ADD TINY TO X ROUNDED MODE IS PROHIBITED
              ON SIZE ERROR DISPLAY "PROH  SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "PROH  STORED"
           END-ADD
           MOVE X TO E DISPLAY "PROH  " E
           MOVE 9999999999999999999999999999999 TO X
           ADD TINY TO X
              ON SIZE ERROR DISPLAY "FITS  SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "FITS  STORED"
           END-ADD
           MOVE X TO E DISPLAY "FITS  " E
           ADD F TO X
              ON SIZE ERROR DISPLAY "OVER  SIZE ERROR"
              NOT ON SIZE ERROR DISPLAY "OVER  STORED"
           END-ADD
           MOVE X TO E DISPLAY "OVER  " E
           ADD 9007199254740992 F F GIVING G
           MOVE G TO E DISPLAY "BIN   " E
           ADD Y F GIVING G
           MOVE G TO E DISPLAY "CUT   " E
           ADD Y F GIVING G ROUNDED
           MOVE G TO E DISPLAY "CUT   " E
           STOP RUN.
