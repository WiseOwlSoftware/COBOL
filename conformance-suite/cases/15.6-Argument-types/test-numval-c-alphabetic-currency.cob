      *>--- conformance-case
      *> id: test-numval-c-alphabetic-currency
      *> rules: [RV-15.6-T21.88, AR-15.94.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. TEST-NUMVAL-C requires the class of argument-1
      *> (D-TABLE-21-WIDER-ARGUMENTS). A refusal: WiseOwl refuses the
      *> program at 2023 with COBOL1627; a compiler that accepts it
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11TNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC A(3) VALUE "EUR".
       01 E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C("EUR 12" C) TO E. *> <<
           DISPLAY "R=" E
           STOP RUN.
