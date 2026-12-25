      *>--- conformance-case
      *> id: numeric-item-first-with-an-object-control
      *> rules: [2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of numeric-item-first-with-an-object: the same
      *> program with an object reference as the first operand. Both
      *> hold the null object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMOBJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE.
       01  N1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O1 TO NULL
           SET O2 TO NULL
           IF O2 = O1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF N1 = 1
               DISPLAY "N1 IS 1"
           END-IF
           STOP RUN.
