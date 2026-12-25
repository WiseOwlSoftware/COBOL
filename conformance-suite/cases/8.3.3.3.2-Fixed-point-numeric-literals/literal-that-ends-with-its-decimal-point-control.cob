      *>--- conformance-case
      *> id: literal-that-ends-with-its-decimal-point-control
      *> rules: [1985-SR-IV.4.2.2.2.2-3, 2002-SR-8.3.1.2.2.1-3,
      *>    2014-SR-8.3.1.2.2.1-3, SR-8.3.3.3.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of literal-that-ends-with-its-decimal-point: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POINTR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE X = (1.0).
           DISPLAY "OK".
           STOP RUN.
