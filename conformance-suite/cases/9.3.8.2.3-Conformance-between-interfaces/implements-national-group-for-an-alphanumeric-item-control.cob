      *>--- conformance-case
      *> id: implements-national-group-for-an-alphanumeric-item-control
      *> rules: [GR-9.3.8.2.3-p3, 2014-GR-9.3.8.1.2-p2,
      *>    2002-GR-9.3.7.1.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of implements-national-group-for-an-alphanumeric-
      *> item: the same program with an alphanumeric group of 6
      *> characters in the class.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. NATGKI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD M.
       END INTERFACE NATGKI.
       IDENTIFICATION DIVISION.
       CLASS-ID. NATGKC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE NATGKI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS NATGKI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS NATGKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATGKM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM NATGKM.
