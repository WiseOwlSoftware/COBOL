      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-size-function
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW by a function. The value of EXP (1000) is
      *>   past the range of the binary64 intermediate in which the
      *>   function is evaluated. The run unit ends in a MOVE to a
      *>   FLOAT-LONG item too, and NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63EF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F FLOAT-LONG VALUE 1000.
       01 R FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE".
           MOVE FUNCTION EXP (F) TO R.
           DISPLAY "NOT REACHED".
           STOP RUN.
