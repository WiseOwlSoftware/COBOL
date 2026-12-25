      *>--- conformance-case
      *> id: dde-picture-on-function-pointer
      *> rules: [2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-picture-on-function-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8: the PICTURE clause shall not be specified for an
      *> item whose usage is function-pointer.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(4) USAGE FUNCTION-POINTER TO F1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM DDEPICFP.
