      *>--- conformance-case
      *> id: l1-class-id-inherits-cycle-direct-control
      *> rules: [SR-11.3.3-4, 2014-SR-11.3.2-4, 2002-SR-11.2.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of l1-class-id-inherits-cycle-direct:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1CYAK INHERITS FROM L1CYBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CYBK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-A.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
       END METHOD SPEAK-A.
       END OBJECT.
       END CLASS L1CYAK.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1CYBK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-B.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "B".
       END METHOD SPEAK-B.
       END OBJECT.
       END CLASS L1CYBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CYMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM L1CYMK.
