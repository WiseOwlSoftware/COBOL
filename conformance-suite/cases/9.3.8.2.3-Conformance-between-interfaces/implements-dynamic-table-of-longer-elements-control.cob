      *>--- conformance-case
      *> id: implements-dynamic-table-of-longer-elements-control
      *> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of implements-dynamic-table-of-longer-elements: the
      *> same program with elements of 2 characters in both groups.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DYNEKI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 H PIC X(2).
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD M.
       END INTERFACE DYNEKI.
       IDENTIFICATION DIVISION.
       CLASS-ID. DYNEKC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE DYNEKI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS DYNEKI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 H PIC X(2).
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
       PROCEDURE DIVISION USING BY REFERENCE P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS DYNEKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNEKM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM DYNEKM.
