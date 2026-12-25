      *>--- conformance-case
      *> id: alphabetic-class-test-of-a-numeric-item
      *> rules: [2002-SR-8.8.4.1.3.2-5, SR-8.8.4.4.3-4,
      *>    2014-SR-8.8.4.1.3.2-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabetic-class-test-of-a-numeric-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NU PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF NU IS ALPHABETIC DISPLAY "A" END-IF
           DISPLAY "DONE"
           STOP RUN.
