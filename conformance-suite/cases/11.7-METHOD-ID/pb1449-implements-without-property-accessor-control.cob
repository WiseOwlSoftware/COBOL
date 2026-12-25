      *>--- conformance-case
      *> id: pb1449-implements-without-property-accessor-control
      *> rules: [GR-11.7.4-6, 2014-GR-11.7-p1, 2002-SR-11.7.2-2,
      *>    2014-SR-11.8.2-2, SR-11.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1449-implements-without-property-accessor:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449JK.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       END INTERFACE PB1449JK.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449NK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449JK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449JK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE BAL TO LK-R.
       END METHOD.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       END OBJECT.
       END CLASS PB1449NK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1449NMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1449NMK.
