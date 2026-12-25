      *>--- conformance-case
      *> id: dde-picture-on-function-pointer-ok
      *> rules: [2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-function-pointer:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F1-C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION F1-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICFP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE FUNCTION-POINTER TO F1-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM DDEPICFP-C.
