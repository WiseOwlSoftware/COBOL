      *>--- conformance-case
      *> id: alphanumeric-property-in-arithmetic-control
      *> rules: [2002-SR-8.4.2.9.2-5, 2014-SR-8.4.2.9.2-5,
      *>    SR-8.4.3.9.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of alphanumeric-property-in-arithmetic: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSNDM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRSNDC
           PROPERTY NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRSNDC.
       01 N PIC 9(4) VALUE 0.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRSNDC "NEW" RETURNING O
           MOVE NM OF O TO W
           DISPLAY "W=" W
           STOP RUN.
       END PROGRAM PRSNDM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRSNDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY NM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X(3).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE "123" TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS PRSNDC.
