      *>--- conformance-case
      *> id: unary-operator-after-a-subscript-without-parenthesis-control
      *> rules: [2002-SR-8.8.1.1-5, 2014-SR-8.8.1.1-5,
      *>    GR-8.8.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> unary-operator-after-a-subscript-without-parenthesis: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPUNA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE ALL "1".
          03 U OCCURS 3.
             05 E PIC 9 OCCURS 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE E (1 (+ 2)) TO R.
           DISPLAY "OK".
           STOP RUN.
