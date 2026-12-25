      *>--- conformance-case
      *> id: inspect-all-figurative-operand
      *> rules: [1985-SR-VI.6.18.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-all-figurative-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPALLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "ABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT Y TALLYING C1 FOR ALL ALL "A".
           DISPLAY "OK".
           STOP RUN.
