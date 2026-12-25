      *>--- conformance-case
      *> id: g2002-override-adds-returning-control
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-override-adds-returning:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRBSBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "BASE".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRBSBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRSBBK INHERITS FROM OVRBSBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVRBSBK.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUTV OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       01 W PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "SUB".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRSBBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVRMNBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM OVRMNBK.
