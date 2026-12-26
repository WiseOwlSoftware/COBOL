      *>--- conformance-case
      *> id: reference-modified-item-as-a-numeric-operand-control
      *> rules: [1985-SR-IV.4.3.8.4.3-3, 2002-SR-8.4.2.3.2-5,
      *>    2014-SR-8.4.2.3.2-5, SR-8.4.3.3.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> reference-modified-item-as-a-numeric-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMARTH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) USAGE COMP VALUE 1.
       01 D PIC 9(4) VALUE 1.
       01 X PIC X(2) VALUE SPACE.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD D TO N
           DISPLAY "OK".
           STOP RUN.
