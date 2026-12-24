      *>--- conformance-case
      *> id: pb8200_float_extreme_standard_decimal
      *> rules: [RV-15.43.4-2, RV-15.58.4-2, 2014-RV-15.39.3-2, 2014-RV-15.54.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8200 - an extreme of a floating-point item is the exact value its format holds.
      *> §2014:15.39.3 RV2, 15.54.3 RV2 and §2023:15.43.4 RV2, 15.58.4 RV2: the value returned is the positive algebraic value of greatest finite magnitude
      *> (LOWEST: the lowest finite algebraic value) that may be represented in argument-1. For a binary32
      *> item it is (2**24 - 1) * 2**104 = 340282346638528859811704183484516925440, for a binary64 one
      *> (2**53 - 1) * 2**971, an integer of 309 digits that ends in 0919299881250404026184124858368.
      *> So an item set to the function's value equals it, the value moved to a FLOAT-LONG item is the same
      *> number there, and moved to PIC S9(31) it leaves its 31 low-order digits (14.6.8: alignment by
      *> decimal point, truncation on either end). Half of the value is exact in binary64 as well: its
      *> digits are 3319264429905852091742258462720 and 0459649940625202013092062429184.
      *> Under standard-decimal arithmetic the returned value is contained in a temporary standard data item
      *> in the intermediate form (§2014:15.4.1, §2023:15.4.1), which has 34 digits, and the item is converted
      *> into the same form where it is compared (§2023:8.8.1.5.2 GR1), both rounded nearest-away-from-zero
      *> (§2023:11.9.11.2 GR4): the two are equal. The function's 34 digits,
      *> 340282346638528859811704183484516900000 for binary32, are what a MOVE to a fixed-point item sends;
      *> the binary64 value's 31 low-order digits are then zero. The COMPUTE is ROUNDED, because the binary32
      *> value nearest to those 34 digits is the extreme and the truncated one is the value below it
      *> (D-ALGEBRAIC-EXTREME-VALUE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8200E.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FE USAGE FLOAT-EXTENDED.
       01 W USAGE FLOAT-LONG.
       01 N PIC S9(31).
       01 E PIC -9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE FS ROUNDED
               = FUNCTION HIGHEST-ALGEBRAIC (FS)
           IF FS
               = FUNCTION HIGHEST-ALGEBRAIC (FS)
               DISPLAY "FS HIGHEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FS HIGHEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FS
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FS)
               TO FS
           IF FS
               = FUNCTION HIGHEST-ALGEBRAIC (FS)
               DISPLAY "FS HIGHEST MOVE EQUAL"
           ELSE
               DISPLAY "FS HIGHEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FS)
               TO W
           IF W
               = FUNCTION HIGHEST-ALGEBRAIC (FS)
               DISPLAY "FS HIGHEST WIDER EQUAL"
           ELSE
               DISPLAY "FS HIGHEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FS)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION HIGHEST-ALGEBRAIC (FS) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE FS ROUNDED
               = FUNCTION LOWEST-ALGEBRAIC (FS)
           IF FS
               = FUNCTION LOWEST-ALGEBRAIC (FS)
               DISPLAY "FS LOWEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FS LOWEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FS
           MOVE FUNCTION LOWEST-ALGEBRAIC (FS)
               TO FS
           IF FS
               = FUNCTION LOWEST-ALGEBRAIC (FS)
               DISPLAY "FS LOWEST MOVE EQUAL"
           ELSE
               DISPLAY "FS LOWEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (FS)
               TO W
           IF W
               = FUNCTION LOWEST-ALGEBRAIC (FS)
               DISPLAY "FS LOWEST WIDER EQUAL"
           ELSE
               DISPLAY "FS LOWEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (FS)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION LOWEST-ALGEBRAIC (FS) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE FL ROUNDED
               = FUNCTION HIGHEST-ALGEBRAIC (FL)
           IF FL
               = FUNCTION HIGHEST-ALGEBRAIC (FL)
               DISPLAY "FL HIGHEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FL HIGHEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FL
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FL)
               TO FL
           IF FL
               = FUNCTION HIGHEST-ALGEBRAIC (FL)
               DISPLAY "FL HIGHEST MOVE EQUAL"
           ELSE
               DISPLAY "FL HIGHEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FL)
               TO W
           IF W
               = FUNCTION HIGHEST-ALGEBRAIC (FL)
               DISPLAY "FL HIGHEST WIDER EQUAL"
           ELSE
               DISPLAY "FL HIGHEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FL)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION HIGHEST-ALGEBRAIC (FL) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE FL ROUNDED
               = FUNCTION LOWEST-ALGEBRAIC (FL)
           IF FL
               = FUNCTION LOWEST-ALGEBRAIC (FL)
               DISPLAY "FL LOWEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FL LOWEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FL
           MOVE FUNCTION LOWEST-ALGEBRAIC (FL)
               TO FL
           IF FL
               = FUNCTION LOWEST-ALGEBRAIC (FL)
               DISPLAY "FL LOWEST MOVE EQUAL"
           ELSE
               DISPLAY "FL LOWEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (FL)
               TO W
           IF W
               = FUNCTION LOWEST-ALGEBRAIC (FL)
               DISPLAY "FL LOWEST WIDER EQUAL"
           ELSE
               DISPLAY "FL LOWEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (FL)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION LOWEST-ALGEBRAIC (FL) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE FE ROUNDED
               = FUNCTION HIGHEST-ALGEBRAIC (FE)
           IF FE
               = FUNCTION HIGHEST-ALGEBRAIC (FE)
               DISPLAY "FE HIGHEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FE HIGHEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FE
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FE)
               TO FE
           IF FE
               = FUNCTION HIGHEST-ALGEBRAIC (FE)
               DISPLAY "FE HIGHEST MOVE EQUAL"
           ELSE
               DISPLAY "FE HIGHEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FE)
               TO W
           IF W
               = FUNCTION HIGHEST-ALGEBRAIC (FE)
               DISPLAY "FE HIGHEST WIDER EQUAL"
           ELSE
               DISPLAY "FE HIGHEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FE)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION HIGHEST-ALGEBRAIC (FE) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           COMPUTE FE ROUNDED
               = FUNCTION LOWEST-ALGEBRAIC (FE)
           IF FE
               = FUNCTION LOWEST-ALGEBRAIC (FE)
               DISPLAY "FE LOWEST COMPUTE EQUAL"
           ELSE
               DISPLAY "FE LOWEST COMPUTE NOT EQUAL"
           END-IF
           MOVE 0 TO FE
           MOVE FUNCTION LOWEST-ALGEBRAIC (FE)
               TO FE
           IF FE
               = FUNCTION LOWEST-ALGEBRAIC (FE)
               DISPLAY "FE LOWEST MOVE EQUAL"
           ELSE
               DISPLAY "FE LOWEST MOVE NOT EQUAL"
           END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (FE)
               TO W
           IF W
               = FUNCTION LOWEST-ALGEBRAIC (FE)
               DISPLAY "FE LOWEST WIDER EQUAL"
           ELSE
               DISPLAY "FE LOWEST WIDER NOT EQUAL"
           END-IF
           MOVE W TO N
           MOVE N TO E
           DISPLAY "WIDER DIGITS " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (FE)
               TO N
           MOVE N TO E
           DISPLAY "FIXED DIGITS " E
           COMPUTE W ROUNDED =
               FUNCTION LOWEST-ALGEBRAIC (FE) / 2
           MOVE W TO N
           MOVE N TO E
           DISPLAY "HALF DIGITS  " E
           STOP RUN.
