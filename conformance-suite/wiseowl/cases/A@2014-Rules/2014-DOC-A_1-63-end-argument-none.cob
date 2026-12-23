      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-argument-none
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-ARGUMENT-FUNCTION  MAX over no occurrence has no argument.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 TG.
          05 E PIC 9 OCCURS 0 TO 3 TIMES DEPENDING ON N.
       01 W PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE"
           COMPUTE W = FUNCTION MAX(E (ALL))
           DISPLAY "NOT REACHED " W
           STOP RUN.
