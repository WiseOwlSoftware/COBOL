      *>--- conformance-case
      *> id: 2014-SR-10_3-2-control
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2, 2002-SR-10.2-3,
      *>    2014-SR-10.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_3-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK".
       END METHOD HELLO.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "HELLO"
           STOP RUN.
       END PROGRAM MAINPROG.
