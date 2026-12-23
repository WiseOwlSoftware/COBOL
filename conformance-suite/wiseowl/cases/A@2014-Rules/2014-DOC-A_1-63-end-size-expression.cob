      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-size-expression
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-ZERO-DIVIDE in an expression of a condition. There is
      *>   no value to compare, so the run unit ends, and NOT REACHED is
      *>   never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE".
           IF 5 / Z > 1 DISPLAY "NOT REACHED"
           ELSE DISPLAY "NOT REACHED".
           STOP RUN.
