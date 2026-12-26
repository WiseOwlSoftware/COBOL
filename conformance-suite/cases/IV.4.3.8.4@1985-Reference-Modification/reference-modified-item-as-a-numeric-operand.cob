      *>--- conformance-case
      *> id: reference-modified-item-as-a-numeric-operand
      *> rules: [1985-SR-IV.4.3.8.4.3-3, 2002-SR-8.4.2.3.2-5,
      *>    2014-SR-8.4.2.3.2-5, SR-8.4.3.3.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: reference-modified-item-as-a-numeric-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMARTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) USAGE COMP VALUE 1.
       01 D PIC 9(4) VALUE 1.
       01 X PIC X(2) VALUE SPACE.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ADD D (1:2) TO N
           DISPLAY "OK".
           STOP RUN.
