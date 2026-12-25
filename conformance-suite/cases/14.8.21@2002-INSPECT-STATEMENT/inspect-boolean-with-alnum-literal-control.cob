      *>--- conformance-case
      *> id: inspect-boolean-with-alnum-literal-control
      *> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4,
      *>    SR-14.9.22.3-4, 2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-boolean-with-alnum-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPBOO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC 1(4) VALUE B"1010".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT BV TALLYING C1 FOR ALL B"1".
           DISPLAY "DONE".
           STOP RUN.
