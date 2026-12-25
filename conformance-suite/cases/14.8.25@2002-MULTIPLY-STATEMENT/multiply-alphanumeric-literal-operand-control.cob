      *>--- conformance-case
      *> id: multiply-alphanumeric-literal-operand-control
      *> rules: [2002-SR-14.8.25.2-3, 2014-SR-14.9.25.2-3,
      *>    SR-14.9.26.3-3, 1985-SR-VI.6.20.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> multiply-alphanumeric-literal-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 2 BY M.
           DISPLAY "DONE".
           STOP RUN.
