      *>--- conformance-case
      *> id: end-method-other-name-in-a-class-control
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of end-method-other-name-in-a-class:
      *> the end marker has the name of the method. The program invokes
      *> the method, which displays its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDMOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ENDMOKC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ENDMOKC "HELLO"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM ENDMOK.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDMOKC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "IN HELLO"
           GOBACK.
       END METHOD HELLO.
       END FACTORY.
       END CLASS ENDMOKC.
