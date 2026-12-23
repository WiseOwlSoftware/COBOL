      *>--- conformance-case
      *> id: pb8141_mod_rem_expression_standard_decimal
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, 2014-RV-15.60.3-1,
      *>    2014-RV-15.72.3-1, RV-15.4.1-L2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB8141 - under ARITHMETIC IS STANDARD-DECIMAL the value
      *> of MOD and of REM "shall equal the value of the equivalent
      *> arithmetic expression" (§2023:15.4.1; §2014:15.4.1), which is
      *>   ((a) - ((b) * FUNCTION INTEGER ((a) / (b))))  for MOD
      *>     (§2023:15.64.4 RV1; §2014:15.60.3 RV1), and the same with
      *>     FUNCTION INTEGER-PART for REM (§2023:15.77.4 RV1;
      *>     §2014:15.72.3 RV1),
      *> each operation rounded to 34 digits, to nearest and away from
      *> zero (§2023:11.9.11.2; §2014:11.9.9.2). It is not the exact
      *> remainder.
      *>   A B  10 ** 34 by 7: the quotient 1428...428.57 is ...429 in
      *>        34 digits; times 7 is 10 ** 34 + 3, 35 digits, 10 ** 34
      *>        in 34; the difference is 0 (the exact remainder is 4).
      *>   C D  34 nines by 2: 4999...999.5 is 5E33, times 2 is 10 **
      *>        34; the difference is -1 (exactly 1).
      *>   E F  the same as A and B for a negative argument-1: 0.
      *>   G    31 nines by 7E-18: the quotient has 49 digits, 34 are
      *>        kept; the difference is -0.002 (exactly 2E-18).
      *>   H-J  controls no operation rounds: 4, -1 and 999.
      *>   K L  the NOTE's relation: the function equals its expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8141D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(31) VALUE 9999999999999999999999999999999.
       01 V PIC 9V9(18) VALUE 0.000000000000000007.
       01 R PIC S9(6)V9(6).
       01 E PIC -(6)9.9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION MOD (10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "A " E.
           COMPUTE R = FUNCTION REM (10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "B " E.
           COMPUTE R = FUNCTION MOD (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "C " E.
           COMPUTE R = FUNCTION REM (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "D " E.
           COMPUTE R = FUNCTION MOD (0 - 10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "E " E.
           COMPUTE R = FUNCTION REM (0 - 10 ** 34, 7).
           MOVE R TO E.
           DISPLAY "F " E.
           COMPUTE R = FUNCTION REM (N, V).
           MOVE R TO E.
           DISPLAY "G " E.
           COMPUTE R = FUNCTION MOD (-11, 5).
           MOVE R TO E.
           DISPLAY "H " E.
           COMPUTE R = FUNCTION REM (-11, 5).
           MOVE R TO E.
           DISPLAY "I " E.
           COMPUTE R = FUNCTION MOD (N, 1000).
           MOVE R TO E.
           DISPLAY "J " E.
           IF FUNCTION MOD (10 ** 34, 7) =
               ((10 ** 34) - ((7) *
               FUNCTION INTEGER ((10 ** 34) / (7))))
               DISPLAY "K EQUAL"
           ELSE
               DISPLAY "K NOT EQUAL"
           END-IF.
           IF FUNCTION REM (N * 1000 + 999, 2) =
               ((N * 1000 + 999) - ((2) *
               FUNCTION INTEGER-PART ((N * 1000 + 999) / (2))))
               DISPLAY "L EQUAL"
           ELSE
               DISPLAY "L NOT EQUAL"
           END-IF.
           STOP RUN.
