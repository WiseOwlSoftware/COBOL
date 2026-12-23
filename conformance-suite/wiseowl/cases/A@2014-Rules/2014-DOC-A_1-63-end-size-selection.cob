      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-size-selection
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW by the product of finite values where the
      *>   floating-point one is the value of MAX over a floating-
      *>   point and a fixed-point argument, into a fixed-point
      *>   receiver. The run unit ends, and NOT REACHED is never
      *>   displayed. The product with the item itself goes on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63ES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F FLOAT-LONG VALUE 1.7E+308.
       01 W PIC 9(5) VALUE 12345.
       01 N PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = F * W.
           DISPLAY "ITEM " N.
           COMPUTE N = FUNCTION MAX (F W) * W.
           DISPLAY "NOT REACHED".
           STOP RUN.
