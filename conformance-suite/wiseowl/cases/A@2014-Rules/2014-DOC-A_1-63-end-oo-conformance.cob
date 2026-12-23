      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-oo-conformance
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-OO-CONFORMANCE  the object is of an unrelated class.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D14A163KA
           CLASS D14A163KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 R USAGE OBJECT REFERENCE D14A163KB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D14A163KA "New" RETURNING U
           DISPLAY "BEFORE"
           SET R TO U AS D14A163KB
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A163K.
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A163KA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS D14A163KA.
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A163KB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS D14A163KB.
