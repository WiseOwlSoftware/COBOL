      *>--- conformance-case
      *> id: pb7932_mod_rem_rounded_past_the_dividend
      *> rules: [RV-15.64.4-1, RV-15.77.4-1, 2014-RV-15.60.3-1,
      *>    2014-RV-15.72.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7932 - under ARITHMETIC IS STANDARD-DECIMAL the value
      *> of MOD and of REM is their equivalent arithmetic expression's
      *> (§2023:15.4.1; §2014:15.4.1), each operation rounded to 34
      *> digits. A quotient that rounds UP to an integer makes the
      *> difference negative, a value no remainder of a positive
      *> argument-1 has:
      *>   A B  MOD and REM of 34 nines by 2: 4999...999.5 is 5E33,
      *>        times 2 is 10 ** 34; the difference is -1 (exactly 1).
      *>   C    REM of 31 nines by 7E-18: the quotient has 49 digits,
      *>        34 are kept; the difference is -0.002 (exactly 2E-18).
      *>   D    B's function equals its expression written out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7932P.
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
           COMPUTE R = FUNCTION MOD (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "A " E.
           COMPUTE R = FUNCTION REM (N * 1000 + 999, 2).
           MOVE R TO E.
           DISPLAY "B " E.
           COMPUTE R = FUNCTION REM (N, V).
           MOVE R TO E.
           DISPLAY "C " E.
           IF FUNCTION REM (N * 1000 + 999, 2) =
               ((N * 1000 + 999) - ((2) *
               FUNCTION INTEGER-PART ((N * 1000 + 999) / (2))))
               DISPLAY "D EQUAL"
           ELSE
               DISPLAY "D NOT EQUAL"
           END-IF.
           STOP RUN.
