      *>--- conformance-case
      *> id: suite14-highest-algebraic-float-binary-32-standard-decimal
      *> rules: [2014-AR-15.39.2-2, AR-15.43.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.39.2 AR2: "If standard arithmetic is in effect,
      *> argument-1 shall not be a data item whose data description
      *> entry specifies FLOAT-BINARY-32"
      *> The program is compiled under ARITHMETIC IS STANDARD-DECIMAL,
      *> one of the forms of standard arithmetic, and argument-1 is a
      *> FLOAT-BINARY-32 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WWF12NP.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION HIGHEST-ALGEBRAIC(F) = 0
               DISPLAY "ZERO"
           END-IF
           STOP RUN.
