      *>--- conformance-case
      *> id: pb7760-implements-returning-table-of-one-occurrence-control
      *> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3,
      *>    2014-SR-11.7.2-9, 2014-SR-11.8.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7760-implements-returning-table-of-one-occurrence:
      *> T is a dynamic-capacity table in both descriptions of the
      *> group, so every variable-length data item corresponds to one
      *> and the program is legal.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB60QI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION RETURNING G.
       END METHOD M1.
       END INTERFACE PB60QI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60QC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB60QI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB60QI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION RETURNING G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60QC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60QM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB60QM.
