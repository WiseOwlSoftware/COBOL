      *>--- conformance-case
      *> id: 2002-SR-10_2-2-2
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2, 2002-SR-10.2-3,
      *>    2014-SR-10.3-3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-10_2-2-2-control
      *> source-format: fixed
      *>---
      *> §2002:10.2: "A source unit may contain one or more divisions,
      *> specified in the following order": identification, environment,
      *> data, procedure. In the method HELLO the environment division
      *> stands after the data division. The control has the two in
      *> order.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
<<     ENVIRONMENT DIVISION.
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
