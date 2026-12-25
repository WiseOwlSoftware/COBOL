      *>--- conformance-case
      *> id: implements-by-value-vs-prototype-by-reference-control
      *> rules: [GR-9.3.8.2.3-1, SR-11.8.3-2, 2014-SR-11.8.2-2,
      *>    2014-GR-9.3.8.1.2-1, 2002-SR-11.7.2-2, 2002-GR-9.3.7.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of implements-by-value-vs-prototype-by-reference:
      *> the method has its parameter BY REFERENCE, as the prototype.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBRV2.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE A.
       END METHOD M.
       END INTERFACE IBRV2.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBRV2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBRV2.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBRV2.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE A.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBRV2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBRV2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PBRV2.
