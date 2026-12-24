      *>--- conformance-case
      *> id: SR-8_4_6_10-p1-control
      *> rules: [SR-8.4.6.10-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of SR-8_4_6_10-p1: the object reference of the
      *> program names no class, and the parameter-name ELEM is
      *> referenced within its class definition only.
       IDENTIFICATION DIVISION.
       CLASS-ID. HLD INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       END OBJECT.
       END CLASS HLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PNMC.
