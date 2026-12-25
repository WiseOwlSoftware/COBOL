      *>--- conformance-case
      *> id: pb7805-data-item-is-no-function-pointer-control
      *> rules: [SR-8.4.3.2.3-4, 2014-SR-8.4.2.2.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7805-data-item-is-no-function-pointer:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNDB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X * 2.
           GOBACK.
       END FUNCTION FNDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTFPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNDB.
       01 NOTFP USAGE POINTER.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
          SET NOTFP TO NULL
           SET FP TO ADDRESS OF FUNCTION FNDB
           MOVE FUNCTION FP (21) TO R
           IF R = 42 DISPLAY "OK" END-IF
           STOP RUN.
       END PROGRAM NOTFPT.
