      *>--- conformance-case
      *> id: pb7760-override-table-of-one-occurrence-control
      *> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3,
      *>    2014-SR-11.7.2-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7760-override-table-of-one-occurrence:
      *> T is a dynamic-capacity table in both descriptions of the
      *> group, so every variable-length data item corresponds to one
      *> and the program is legal.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB60KB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60KB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60KS INHERITS PB60KB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60KB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60KS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60KM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB60KM.
