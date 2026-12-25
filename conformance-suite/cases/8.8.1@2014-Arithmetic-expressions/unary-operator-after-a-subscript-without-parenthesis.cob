      *>--- conformance-case
      *> id: unary-operator-after-a-subscript-without-parenthesis
      *> rules: [2002-SR-8.8.1.1-5, 2014-SR-8.8.1.1-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: unary-operator-after-a-subscript-without-parenthesis-control
      *>---
      *> §2014:8.8.1.1 SR5: a unary operator that is the first operator
      *> of an expression "shall be immediately preceded by a left
      *> parenthesis if that arithmetic expression immediately follows
      *> an identifier or another arithmetic expression". The two
      *> subscripts of E are 1 and + 2; without the parenthesis the text
      *> holds one subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPUNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE ALL "1".
          03 U OCCURS 3.
             05 E PIC 9 OCCURS 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE E (1 + 2) TO R.
           DISPLAY "OK".
           STOP RUN.
