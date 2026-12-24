      *>--- conformance-case
      *> id: suite14-numval-c-currency-national
      *> rules: [2002-AR-15.55.2-2, 2014-AR-15.63.2-2, AR-15.68.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.63.2 AR2: "Argument-2, if specified, shall be of the
      *> same class as argument-1."
      *> The currency string is national and argument-1 is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1PBIU8O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "12.50".
       01 N PIC 9(4)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION NUMVAL-C(A N"EUR")
           STOP RUN.
