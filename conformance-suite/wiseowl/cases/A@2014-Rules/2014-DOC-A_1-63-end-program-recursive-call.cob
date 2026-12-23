      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-program-recursive-call
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-PROGRAM-RECURSIVE-CALL  a CALL without ON EXCEPTION.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163Q.
       PROCEDURE DIVISION.
           DISPLAY "START"
           CALL "D14A163QS"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A163Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163QS.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           CALL "D14A163Q"
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM D14A163QS.
