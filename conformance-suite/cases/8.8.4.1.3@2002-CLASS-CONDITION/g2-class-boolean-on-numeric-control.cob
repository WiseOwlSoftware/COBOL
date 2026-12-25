      *>--- conformance-case
      *> id: g2-class-boolean-on-numeric-control
      *> rules: [2002-SR-8.8.4.1.3.2-4, SR-8.8.4.4.3-5,
      *>    2014-SR-8.8.4.1.3.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-class-boolean-on-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLB01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OP PIC 9(4) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF OP IS NUMERIC DISPLAY "B" END-IF
           STOP RUN.
