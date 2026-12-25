      *>--- conformance-case
      *> id: relation-boolean-literal-first-control
      *> rules: [2002-SR-8.8.4.1.1.2-3, 2014-SR-8.8.4.1.1.2-3,
      *>    SR-8.8.4.2.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of relation-boolean-literal-first: the same
      *> program with an alphanumeric literal as the first operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBOOL1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF "1" = X1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
