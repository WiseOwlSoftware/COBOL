      *>--- conformance-case
      *> id: strong-group-ordering-inner-boolean-control
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong-group-ordering-inner-boolean: the same
      *> program with the operator =. The elementary items are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRINB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-G TYPEDEF STRONG.
           05  N PIC 9.
           05  G.
               10  BL PIC 1(4).
       01  A TYPE T-G.
       01  B TYPE T-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO N OF A N OF B
           MOVE B"0101" TO BL OF A BL OF B
           IF A = B
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
