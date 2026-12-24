      *>--- conformance-case
      *> id: suite14-numval-is-no-integer-function
      *> rules: [2002-RV-15.5-T22.49, 2014-RV-15.6-T22.56,
      *>    RV-15.6-T21.61]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 56: "NUMVAL | Anum1 or Nat1 | Num"
      *> The type of NUMVAL is numeric, and argument-1 of
      *> DATE-OF-INTEGER shall be an integer: an expression that will
      *> always result in an integer value (§2014:15.3 AR5). The value
      *> here happens to be whole, so only the type of the function
      *> decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1MSUFJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION NUMVAL("12"))
           STOP RUN.
