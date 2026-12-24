      *>--- conformance-case
      *> id: suite14-log10-is-no-integer-function
      *> rules: [2002-RV-15.5-T22.39, 2014-RV-15.6-T22.46,
      *>    RV-15.6-T21.50]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 46: "LOG10 | Num1 | Num | Logarithm to
      *> base 10 of argument-1"
      *> The type of LOG10 is numeric, and argument-1 of DATE-OF-INTEGER
      *> shall be an integer: an expression that will always result in
      *> an integer value (§2014:15.3 AR5). The value here happens to be
      *> whole, so only the type of the function decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1CHBM45.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION LOG10(10))
           STOP RUN.
