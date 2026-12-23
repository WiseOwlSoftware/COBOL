      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-function-not-found
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-FUNCTION-NOT-FOUND (EC-PROGRAM-NOT-FOUND at 2002).
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D14A163SF PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION D14A163SF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION D14A163SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE"
           COMPUTE W = D14A163SF()
           DISPLAY "NOT REACHED"
           STOP RUN.
