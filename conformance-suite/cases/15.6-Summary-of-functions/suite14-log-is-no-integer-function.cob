      *>--- conformance-case
      *> id: suite14-log-is-no-integer-function
      *> rules: [2002-RV-15.5-T22.38, 2014-RV-15.6-T22.45,
      *>    RV-15.6-T21.49]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 45: "LOG | Num1 | Num | Natural
      *> logarithm of argument-1"
      *> The type of LOG is numeric, and argument-1 of DATE-OF-INTEGER
      *> shall be an integer: an expression that will always result in
      *> an integer value (§2014:15.3 AR5). The value here happens to be
      *> whole, so only the type of the function decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4NAIBE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION LOG(1))
           STOP RUN.
