      *>--- conformance-case
      *> id: function-address-as-receiving-operand-of-set-control
      *> rules: [2014-SR-8.4.2.12.2-3, SR-8.4.3.12.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of function-address-as-receiving-operand-of-set:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADSTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
           MOVE "R" TO L-R
           GOBACK.
       END FUNCTION FADSTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADSTM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADSTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FADSTF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION FADSTF
           IF FP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM FADSTM-C.
