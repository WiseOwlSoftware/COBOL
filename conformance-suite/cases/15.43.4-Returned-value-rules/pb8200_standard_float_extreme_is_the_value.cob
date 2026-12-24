      *>--- conformance-case
      *> id: pb8200_standard_float_extreme_is_the_value
      *> rules: [RV-15.43.4-2, RV-15.58.4-2, 2014-RV-15.39.3-2, 2014-RV-15.54.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> kb/Work PB8200 - an extreme of a floating-point item is the exact value its format holds.
      *> §2014:15.39.3 RV2, 15.54.3 RV2 and §2023:15.43.4 RV2, 15.58.4 RV2: the value returned is the positive algebraic value of greatest finite magnitude
      *> (LOWEST: the lowest finite algebraic value) that may be represented in argument-1. For a binary32
      *> item it is (2**24 - 1) * 2**104 = 340282346638528859811704183484516925440, for a binary64 one
      *> (2**53 - 1) * 2**971, an integer of 309 digits that ends in 0919299881250404026184124858368.
      *> So an item set to the function's value equals it, the value moved to a FLOAT-BINARY-64 item is the same
      *> number there, and moved to PIC S9(31) it leaves its 31 low-order digits (14.6.8: alignment by
      *> decimal point, truncation on either end). Half of the value is exact in binary64 as well: its
      *> digits are 3319264429905852091742258462720 and 0459649940625202013092062429184.
      *> The shortest decimal image 3.4028235E+38 is above the binary32 value and is not it.
      *> The COMPUTEs are ROUNDED: a native intermediate of fewer digits than the extreme still lands on it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8200C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B32 USAGE FLOAT-BINARY-32.
       01 B64 USAGE FLOAT-BINARY-64.
       01 W USAGE FLOAT-BINARY-64.
       01 N PIC S9(31).
       01 E PIC -9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B32 ROUNDED
               = FUNCTION HIGHEST-ALGEBRAIC (B32)
           IF B32
               = FUNCTION HIGHEST-ALGEBRAIC (B32)
               DISPLAY "B32 HIGHEST COMPUTE EQUAL"
           ELSE
               DISPLAY "B32 HIGHEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO B32
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B32)
               TO B32
           IF B32
               = FUNCTION HIGHEST-ALGEBRAIC (B32)
               DISPLAY "B32 HIGHEST MOVE EQUAL"
           ELSE
               DISPLAY "B32 HIGHEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B32)
               TO W
           IF W
               = FUNCTION HIGHEST-ALGEBRAIC (B32)
               DISPLAY "B32 HIGHEST WIDER EQUAL"
           ELSE
               DISPLAY "B32 HIGHEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B32)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION HIGHEST-ALGEBRAIC (B32) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE B32 ROUNDED
               = FUNCTION LOWEST-ALGEBRAIC (B32)
           IF B32
               = FUNCTION LOWEST-ALGEBRAIC (B32)
               DISPLAY "B32 LOWEST COMPUTE EQUAL"
           ELSE
               DISPLAY "B32 LOWEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO B32
           MOVE FUNCTION LOWEST-ALGEBRAIC (B32)
               TO B32
           IF B32
               = FUNCTION LOWEST-ALGEBRAIC (B32)
               DISPLAY "B32 LOWEST MOVE EQUAL"
           ELSE
               DISPLAY "B32 LOWEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (B32)
               TO W
           IF W
               = FUNCTION LOWEST-ALGEBRAIC (B32)
               DISPLAY "B32 LOWEST WIDER EQUAL"
           ELSE
               DISPLAY "B32 LOWEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (B32)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION LOWEST-ALGEBRAIC (B32) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE B64 ROUNDED
               = FUNCTION HIGHEST-ALGEBRAIC (B64)
           IF B64
               = FUNCTION HIGHEST-ALGEBRAIC (B64)
               DISPLAY "B64 HIGHEST COMPUTE EQUAL"
           ELSE
               DISPLAY "B64 HIGHEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO B64
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B64)
               TO B64
           IF B64
               = FUNCTION HIGHEST-ALGEBRAIC (B64)
               DISPLAY "B64 HIGHEST MOVE EQUAL"
           ELSE
               DISPLAY "B64 HIGHEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B64)
               TO W
           IF W
               = FUNCTION HIGHEST-ALGEBRAIC (B64)
               DISPLAY "B64 HIGHEST WIDER EQUAL"
           ELSE
               DISPLAY "B64 HIGHEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (B64)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION HIGHEST-ALGEBRAIC (B64) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE B64 ROUNDED
               = FUNCTION LOWEST-ALGEBRAIC (B64)
           IF B64
               = FUNCTION LOWEST-ALGEBRAIC (B64)
               DISPLAY "B64 LOWEST COMPUTE EQUAL"
           ELSE
               DISPLAY "B64 LOWEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO B64
           MOVE FUNCTION LOWEST-ALGEBRAIC (B64)
               TO B64
           IF B64
               = FUNCTION LOWEST-ALGEBRAIC (B64)
               DISPLAY "B64 LOWEST MOVE EQUAL"
           ELSE
               DISPLAY "B64 LOWEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (B64)
               TO W
           IF W
               = FUNCTION LOWEST-ALGEBRAIC (B64)
               DISPLAY "B64 LOWEST WIDER EQUAL"
           ELSE
               DISPLAY "B64 LOWEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (B64)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION LOWEST-ALGEBRAIC (B64) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           STOP RUN.
