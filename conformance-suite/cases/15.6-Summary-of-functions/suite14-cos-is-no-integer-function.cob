      *>--- conformance-case
      *> id: suite14-cos-is-no-integer-function
      *> rules: [2002-RV-15.5-T22.10, 2014-RV-15.6-T22.11,
      *>    RV-15.6-T21.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.6 Table 22 row 11: "COS | Num1 | Num | Cosine of
      *> argument-1"
      *> The type of COS is numeric, and argument-1 of DATE-OF-INTEGER
      *> shall be an integer: an expression that will always result in
      *> an integer value (§2014:15.3 AR5). The value here happens to be
      *> whole, so only the type of the function decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12MMIMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =
               FUNCTION DATE-OF-INTEGER
               (FUNCTION COS(0))
           STOP RUN.
