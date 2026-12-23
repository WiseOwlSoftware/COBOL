      *>--- conformance-case
      *> id: test-numval-c-alphabetic-currency-control
      *> rules: [RV-15.6-T21.88]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The control of test-numval-c-alphabetic-currency.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11TNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X(3) VALUE "EUR".
       01 E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C("EUR 12" C) TO E.
           DISPLAY "R=" E
           STOP RUN.
