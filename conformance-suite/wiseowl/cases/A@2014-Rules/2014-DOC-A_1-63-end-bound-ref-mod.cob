      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-bound-ref-mod
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-REF-MOD  9 characters of a PIC X(5) item.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "ABCDE".
       01 W PIC X(9) VALUE "WWWWWWWWW".
       01 N PIC 99 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE"
           MOVE X (1:N) TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
