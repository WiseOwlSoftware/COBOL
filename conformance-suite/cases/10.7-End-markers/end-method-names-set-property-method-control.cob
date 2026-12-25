      *>--- conformance-case
      *> id: end-method-names-set-property-method-control
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of end-method-names-set-property-method: the end
      *> marker without a name.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDSETKC INHERITS FROM BASE.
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
       METHOD-ID. SET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9.
       PROCEDURE DIVISION USING LK-V.
       SMAIN.
           MOVE LK-V TO W-V.
       END METHOD.
       END OBJECT.
       END CLASS ENDSETKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDSETKP.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM ENDSETKP.
