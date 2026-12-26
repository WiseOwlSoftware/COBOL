      *>--- conformance-case
      *> id: function-address-of-an-intrinsic-function-control
      *> rules: [SR-8.4.3.12.3-2, 2014-SR-8.4.2.12.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of function-address-of-an-intrinsic-function:
      *> the name is that of a function prototype.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M108FBF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION M108FBF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M108FBF
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO M108FBF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FP TO ADDRESS OF FUNCTION M108FBF
           IF FP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "AN ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM M108FB.
