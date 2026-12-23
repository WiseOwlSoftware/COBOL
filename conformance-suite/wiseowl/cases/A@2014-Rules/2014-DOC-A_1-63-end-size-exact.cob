      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-size-exact
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW, a value past the exact range of the
      *>   native intermediate, 10 ** 6145. The run unit ends, and
      *>   NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63EE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 9999999999999999999999999999999.
       01 R PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A ** 190.
           DISPLAY "BEFORE".
           COMPUTE R = A ** 300.
           DISPLAY "NOT REACHED".
           STOP RUN.
