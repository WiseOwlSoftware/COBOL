      *>--- conformance-case
      *> id: 2014-DOC-A_1-93
      *> rules: [2014-DOC-A.1-93]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.3 GR7 b): "If the method is not found or the resources
      *> necessary to execute the method are not available, the EC-OO-METHOD
      *> exception condition is set to exist"; which resources are checked is
      *> the implementor's. The determination (A.1 item 102 of 2023, shared
      *> by 2014-DOC-A.1-93): the stack the activation needs. DEEP invokes
      *> itself without end; the invocation that has no stack left sets the
      *> condition, and the declarative of the invoking DEEP names it. A
      *> compiler that did not check the stack would end the run unit with no
      *> NO-STACK line.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. D14A193C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D14A193C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DEEP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NO-STACK=" FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           INVOKE D14A193C "DEEP".
       END METHOD DEEP.
       END FACTORY.
       END CLASS D14A193C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A193.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D14A193C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           INVOKE D14A193C "DEEP"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A193.
