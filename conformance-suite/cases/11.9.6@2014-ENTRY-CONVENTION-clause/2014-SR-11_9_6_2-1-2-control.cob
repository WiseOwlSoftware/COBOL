      *>--- conformance-case
      *> id: 2014-SR-11_9_6_2-1-2-control
      *> rules: [2014-SR-11.9.6.2-1, 2002-SR-11.8.5.2-1, SR-11.9.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_9_6_2-1-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. EC18CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS EC18CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC18CMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM EC18CMK.
