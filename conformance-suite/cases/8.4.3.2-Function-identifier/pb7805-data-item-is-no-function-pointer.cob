      *>--- conformance-case
      *> id: pb7805-data-item-is-no-function-pointer
      *> rules: [SR-8.4.3.2.3-4, 2014-SR-8.4.2.2.2-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb7805-data-item-is-no-function-pointer-control
      *>---
      *> ISO SR4 of the function-identifier (2014 8.4.2.2.2, 2023
      *> 8.4.3.2.3): "Function-pointer-name-1 shall be defined as a
      *> function-pointer data item." NOTFP is a data item described
      *> with USAGE POINTER. pb7805_function_pointer_name is the
      *> program with the function-pointer.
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
<<         MOVE FUNCTION NOTFP (21) TO R
           IF R = 42 DISPLAY "OK" END-IF
           STOP RUN.
       END PROGRAM NOTFPT.
