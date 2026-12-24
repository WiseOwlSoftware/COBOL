      *>--- conformance-case
      *> id: suite14-fraction-part-is-no-integer-function
      *> rules: [2002-RV-15.5-T22.27, 2014-RV-15.6-T22.32,
      *>    RV-15.6-T21.36]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 32: "FRACTION-PART | Num1 | Num"
      *> The type of FRACTION-PART is numeric, and argument-1 of
      *> DATE-OF-INTEGER shall be an integer: an expression that will
      *> always result in an integer value (§2014:15.3 AR5). The value
      *> here happens to be whole, so only the type of the function
      *> decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1HIWTX7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION FRACTION-PART(1.5))
           STOP RUN.
