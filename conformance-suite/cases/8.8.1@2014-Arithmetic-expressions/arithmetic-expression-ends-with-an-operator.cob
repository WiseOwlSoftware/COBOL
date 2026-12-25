      *>--- conformance-case
      *> id: arithmetic-expression-ends-with-an-operator
      *> rules: [2002-SR-8.8.1.1-5, 2014-SR-8.8.1.1-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: arithmetic-expression-ends-with-an-operator-control
      *>---
      *> §2014:8.8.1.1 SR5: an arithmetic expression "may end only with
      *> a ')', an identifier, or a literal". The one on the marked line
      *> ends with an operator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE R = A *.
           DISPLAY "OK".
           STOP RUN.
