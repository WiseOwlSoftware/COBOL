      *>--- conformance-case
      *> id: 2002-SR-10_2-2-2-control
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2, 2002-SR-10.2-3,
      *>    2014-SR-10.3-3, 2002-FMT-10.5.1, 2014-FMT-10.6.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-10_2-2-2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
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
