      *>--- conformance-case
      *> id: arithmetic-expression-ends-with-an-operator-control
      *> rules: [2002-SR-8.8.1.1-5, 2014-SR-8.8.1.1-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of arithmetic-expression-ends-with-an-operator: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPEND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * 2.
           DISPLAY "OK".
           STOP RUN.
