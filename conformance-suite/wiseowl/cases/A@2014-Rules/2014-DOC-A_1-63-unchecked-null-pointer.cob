      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-null-pointer
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-PTR-NULL  SET UP BY of a pointer that holds NULL refers
      *>     to no storage: the pointer keeps NULL, and execution goes
      *>     on. A reference to a based item at NULL ends the run unit
      *>     (2014-DOC-A_1-63-other-fatal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO NULL
           SET P UP BY 4
           IF P = NULL DISPLAY "NULL UP UNCHANGED".
           DISPLAY "END".
           STOP RUN.
