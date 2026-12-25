      *>--- conformance-case
      *> id: parentheses-around-a-move-operand-control
      *> rules: [1985-SR-IV.4.2.1-4, 2002-SR-8.3.2-4, 2014-SR-8.3.2-4,
      *>    SR-8.3.5-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of parentheses-around-a-move-operand: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARMOVE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO B.
           DISPLAY "OK".
           STOP RUN.
