      *>--- conformance-case
      *> id: 2002-SR-11_6_2-4-control
      *> rules: [2002-SR-11.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-11_6_2-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTCK.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PARENT".
       END METHOD GREET.
       END OBJECT.
       END CLASS PARENTCK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDCK INHERITS PARENTCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCK.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD".
       END METHOD GREET.
       END OBJECT.
       END CLASS CHILDCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1162MK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM SR1162MK.
