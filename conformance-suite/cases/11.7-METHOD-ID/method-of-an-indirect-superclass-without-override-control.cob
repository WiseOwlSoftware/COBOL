      *>--- conformance-case
      *> id: method-of-an-indirect-superclass-without-override-control
      *> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4, 2002-SR-11.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> method-of-an-indirect-superclass-without-override: M of the
      *> last class has the OVERRIDE phrase.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWKA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS MISWKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWKB INHERITS FROM MISWKA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MISWKA.
       END CLASS MISWKB.
       IDENTIFICATION DIVISION.
       CLASS-ID. MISWKC INHERITS FROM MISWKB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MISWKB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "C-M".
       END METHOD M.
       END OBJECT.
       END CLASS MISWKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MISWKM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM MISWKM.
