*>--- conformance-case
*> id: pb225-float-class-not-standard-float-control
*> rules: [SR-8.8.4.4.3-7, 2014-SR-8.8.4.1.3.2-7]
*> accept: {from: 2014}
*> requires: [A.3-17, A.3-22]
*> source-format: free
*>---
*> The control of
*> pb225-float-class-not-standard-float:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225NOTSTDFLOAT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 1.
       01 F2 USAGE FLOAT-BINARY-64 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF F2 IS FLOAT-INFINITY DISPLAY "INF" END-IF
           DISPLAY "DONE"
           STOP RUN.
