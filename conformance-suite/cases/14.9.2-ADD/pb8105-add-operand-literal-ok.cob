      *>--- conformance-case
      *> id: pb8105-add-operand-literal-ok
      *> rules: [1985-SR-VI.6.6.3-2, 2002-SR-14.8.2.2-3,
      *>    2014-SR-14.9.2.2-3, SR-14.9.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb8105-add-operand-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8105D-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 100.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO N
           STOP RUN.
