      *>--- conformance-case
      *> id: inspect-numeric-literal-operand
      *> rules: [1985-SR-VI.6.18.3-3, 2002-SR-14.8.21.2-3,
      *>    2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-numeric-literal-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPNLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "1212".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT Y TALLYING C1 FOR ALL 1.
           DISPLAY "OK".
           STOP RUN.
