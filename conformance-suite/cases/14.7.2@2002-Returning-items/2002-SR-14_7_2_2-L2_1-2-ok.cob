      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L2_1-2-ok
      *> rules: [2002-SR-14.7.2.2-L2.1, 2014-SR-14.8.2.2-L2.1,
      *>    GR-14.8.3.3-L2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_7_2_2-L2_1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS CC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CC-C.
       01 RES PIC $$$9.99.
       PROCEDURE DIVISION.
           INVOKE CC-C "NEW" RETURNING O
           INVOKE O "GETV" RETURNING RES
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. CC-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC $$$9.99.
       PROCEDURE DIVISION RETURNING LV.
           MOVE 12.5 TO LV
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS CC-C.
