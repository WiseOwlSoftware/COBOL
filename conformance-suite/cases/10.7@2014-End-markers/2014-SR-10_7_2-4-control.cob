      *>--- conformance-case
      *> id: 2014-SR-10_7_2-4-control
      *> rules: [2014-SR-10.7.2-4, 2002-SR-10.6.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_7_2-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETERK.
       PROCEDURE DIVISION.
           INVOKE GREETERK "HELLO"
           STOP RUN.
       END PROGRAM MAINPK.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETERK.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS GREETERK.
