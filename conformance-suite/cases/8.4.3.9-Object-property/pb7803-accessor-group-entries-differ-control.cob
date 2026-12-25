      *>--- conformance-case
      *> id: pb7803-accessor-group-entries-differ-control
      *> rules: [SR-8.4.3.9.3-7, 2002-SR-8.4.2.9.2-7, 2014-SR-8.4.2.9.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7803-accessor-group-entries-differ:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803M2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7803C2
           PROPERTY VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB7803C2.
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7803C2 "NEW" RETURNING A
           MOVE "12AB" TO VAL OF A
           MOVE VAL OF A TO T
           DISPLAY T
           STOP RUN.
       END PROGRAM PB7803M2.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7803C2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC X(4) VALUE "07XY".
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R.
          05 R-N PIC 9(2).
          05 R-X PIC X(2).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-VAL TO LK-R
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V.
          05 V-N PIC 9(2).
          05 V-X PIC X(2).
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB7803C2.
