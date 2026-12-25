      *>--- conformance-case
      *> id: pb7803-accessor-synchronized-differs-control
      *> rules: [SR-8.4.3.9.3-7, 2002-SR-8.4.2.9.2-7,
      *>    2014-SR-8.4.2.9.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7803-accessor-synchronized-differs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7803C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC 9(3) COMP VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(3) COMP.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-VAL TO LK-R
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(3) COMP.
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB7803C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803M1-C.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PB7803M1-C.
