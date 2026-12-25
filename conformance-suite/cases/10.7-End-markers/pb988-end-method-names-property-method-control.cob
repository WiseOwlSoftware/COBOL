      *>--- conformance-case
      *> id: pb988-end-method-names-property-method-control
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-method-names-property-method:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB988KK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9.
       PROCEDURE DIVISION RETURNING LK-V.
       GMAIN.
           MOVE W-V TO LK-V.
       END METHOD.
       END OBJECT.
       END CLASS PB988KK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988KMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB988KMK.
