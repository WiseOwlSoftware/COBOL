*>--- conformance-case
*> id: suite14_exp_standard_decimal
*> rules: [GR-8.8.1.5.4-2, RV-15.4.1-1, RV-15.4.1-2, FMT-15.27.2,
*>    FMT-15.35.2, 2014-GR-8.8.1.5.3-2, 2014-RV-15.24.2-4,
*>    2014-RV-15.4.1-1, 2014-RV-15.31.3-1, 2014-RV-15.32.3-1,
*>    2014-FMT-15.31.1, RV-15.34.4-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
      *> EXP, EXP10, E and PI under standard-decimal arithmetic. The
      *> value of EXP is that of FUNCTION E ** (argument-1), and the
      *> value of EXP10 that of 10 ** (argument-1) (§2014:15.31.3 RV1,
      *> 15.32.3 RV1). A power with an exponent above 4 is evaluated as
      *> the implementor defines (§2014:8.8.1.5.3 GR2), so 10 to the
      *> power 23 is rounded to an integer before it is shown.
      *> E and PI are 2.718281828459045235360287471352662 and
      *> 3.141592653589793238462643383279503, truncated to 30 decimals.
      *> E less its first 28 decimals is 52662 at the 33rd decimal, so
      *> 1.0E+33 times the difference is 52662: its last three digits,
      *> 662, are there (§2014:15.24.2 RV4).
      *> The value of a power whose exponent is not an integer is the
      *> implementor's (§2014:8.8.1.5.3 GR2), so for EXP10 (0.5) only its
      *> equality with 10 ** 0.5 is shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXPD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E30  PIC 9V9(30).
       01 PI30 PIC 9V9(30).
       01 R25  PIC 9(25).
       01 E5   PIC Z(8)9.99.
01  R25-E PIC ZZZZZZZZZZZZZZZZZZZZZZZZ9.
01  E30-E PIC 9.999999999999999999999999999999.
01  PI30-E PIC 9.999999999999999999999999999999.


       PROCEDURE DIVISION.
           IF FUNCTION EXP(2) = FUNCTION E ** 2
             DISPLAY "EXP-EAE=EQ"
           ELSE
             DISPLAY "EXP-EAE=NE"
           END-IF.
           COMPUTE R25 ROUNDED = FUNCTION EXP10(23).
           MOVE R25 TO R25-E
           DISPLAY "E23=" R25-E.
           COMPUTE E30 = FUNCTION E.
           MOVE E30 TO E30-E
           DISPLAY "E=" E30-E.
           COMPUTE E5 =
             (FUNCTION E - 2.7182818284590452353602874713) * 1.0E+33.
           DISPLAY "E-LAST=" E5.
           COMPUTE PI30 = FUNCTION PI.
           MOVE PI30 TO PI30-E
           DISPLAY "PI=" PI30-E.
           IF FUNCTION EXP10(0.5) = 10 ** 0.5
             DISPLAY "EXP10-EAE=EQ"
           ELSE
             DISPLAY "EXP10-EAE=NE"
           END-IF.
           STOP RUN.
