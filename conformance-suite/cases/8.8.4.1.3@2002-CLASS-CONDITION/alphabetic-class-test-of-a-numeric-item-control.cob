      *>--- conformance-case
      *> id: alphabetic-class-test-of-a-numeric-item-control
      *> rules: [2002-SR-8.8.4.1.3.2-5, SR-8.8.4.4.3-4,
      *>    2014-SR-8.8.4.1.3.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> alphabetic-class-test-of-a-numeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHNUM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NU PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NU IS NUMERIC DISPLAY "A" END-IF
           DISPLAY "DONE"
           STOP RUN.
