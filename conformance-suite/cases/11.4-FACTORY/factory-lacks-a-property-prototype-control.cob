      *>--- conformance-case
      *> id: factory-lacks-a-property-prototype-control
      *> rules: [2002-SR-11.3.2-2, 2014-SR-11.4.2-2, SR-11.4.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of factory-lacks-a-property-prototype: the factory
      *> has the get property method.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLPPJK.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       END INTERFACE FLPPJK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FLPPNK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE FLPPJK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS FLPPJK.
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
       END FACTORY.
       END CLASS FLPPNK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLPPNMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FLPPNMK.
