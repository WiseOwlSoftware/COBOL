      *>--- conformance-case
      *> id: suite14-combined-datetime-is-no-integer-function
      *> rules: [2014-RV-15.6-T22.10, RV-15.6-T21.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 10: "COMBINED-DATETIME | Int1, Num2 |
      *> Num"
      *> The type of COMBINED-DATETIME is numeric, and argument-1 of
      *> DATE-OF-INTEGER shall be an integer: an expression that will
      *> always result in an integer value (§2014:15.3 AR5). The value
      *> here happens to be whole, so only the type of the function
      *> decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WW1WMW9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION COMBINED-DATETIME(1, 0))
           STOP RUN.
