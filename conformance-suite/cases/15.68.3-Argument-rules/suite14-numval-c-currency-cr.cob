      *>--- conformance-case
      *> id: suite14-numval-c-currency-cr
      *> rules: [2002-AR-15.55.2-2, 2014-AR-15.63.2-2, AR-15.68.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.63.2 AR2: "or the two consecutive letters 'CR' or
      *> 'DB', whether in uppercase or lowercase or a combination of
      *> uppercase and lowercase"
      *> The currency string holds the letters CR, in two cases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WIWM0OQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "12.50".
       01 N PIC 9(4)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION NUMVAL-C(A "aCr")
           STOP RUN.
