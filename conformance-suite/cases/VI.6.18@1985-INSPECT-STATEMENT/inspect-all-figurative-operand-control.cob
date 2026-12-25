      *>--- conformance-case
      *> id: inspect-all-figurative-operand-control
      *> rules: [1985-SR-VI.6.18.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-all-figurative-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPALLF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "ABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT Y TALLYING C1 FOR ALL "A".
           DISPLAY "OK".
           STOP RUN.
