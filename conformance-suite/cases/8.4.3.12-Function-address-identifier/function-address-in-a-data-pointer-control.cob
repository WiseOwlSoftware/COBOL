      *>--- conformance-case
      *> id: function-address-in-a-data-pointer-control
      *> rules: [GR-8.4.3.12.4-1, 2014-GR-8.4.2.12.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of function-address-in-a-data-pointer: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R.
           GOBACK.
       END FUNCTION FADDRFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRDPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 FP USAGE FUNCTION-POINTER TO FADDRFN.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET FP TO NULL.
           SET FP TO ADDRESS OF FUNCTION FADDRFN.
           IF FP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.
       END PROGRAM FADDRDPC.
