      *>--- conformance-case
      *> id: 2014-GR-11_7_3-5-control
      *> rules: [2014-GR-11.7.3-5, GR-11.7.4-5, 2002-GR-11.6.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-11_7_3-5: X without the qualifier is the
      *> item of the method.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OG.
          05 X PIC X(3) VALUE "OBJ".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X PIC X(3) VALUE "MTH".
       PROCEDURE DIVISION.
           DISPLAY X.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18MK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBK.
       PROCEDURE DIVISION.
           INVOKE CBK "NEW" RETURNING O.
           INVOKE O "SHOWIT".
           STOP RUN.
       END PROGRAM R18MK.
