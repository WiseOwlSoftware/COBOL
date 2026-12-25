      *>--- conformance-case
      *> id: l1c19-numeric-literal-without-digit-control
      *> rules: [SR-8.3.3.3.2-1, 2014-SR-8.3.1.2.2.1-1,
      *>    2002-SR-8.3.1.2.2.1-1, 1985-SR-IV.4.2.2.2.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c19-numeric-literal-without-digit:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19K-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD +1 TO N
           ADD +1 TO N
           DISPLAY "OK"
           STOP RUN.
