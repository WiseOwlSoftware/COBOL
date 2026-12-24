      *>--- conformance-case
      *> id: suite14-numval-f-is-no-integer-function
      *> rules: [2014-RV-15.6-T22.58, RV-15.6-T21.63]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 58: "NUMVAL-F | Anum1 or Nat1 | Num"
      *> The type of NUMVAL-F is numeric, and argument-1 of
      *> DATE-OF-INTEGER shall be an integer: an expression that will
      *> always result in an integer value (§2014:15.3 AR5). The value
      *> here happens to be whole, so only the type of the function
      *> decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UMJGGJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION NUMVAL-F("1.2E+1"))
           STOP RUN.
