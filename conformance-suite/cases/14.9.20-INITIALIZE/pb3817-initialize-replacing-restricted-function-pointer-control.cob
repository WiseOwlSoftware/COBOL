*>--- conformance-case
*> id: pb3817-initialize-replacing-restricted-function-pointer-control
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-13.18.60.4-26, SR-14.9.39.3-20,
*>    2014-SR-14.9.19.2-3, 2014-GR-13.18.60.3-25]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb3817-initialize-replacing-restricted-function-pointer:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBFC3817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC 9(9).
       01 L-RES PIC 9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           GOBACK.
       END FUNCTION PBFC3817.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBFD3817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC X(2).
       01 L-RES PIC 9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           GOBACK.
       END FUNCTION PBFD3817.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBFC3817
           FUNCTION PBFD3817.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO PBFC3817.
       01 FP2 USAGE FUNCTION-POINTER TO PBFD3817.
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP1 TO ADDRESS OF FUNCTION PBFC3817
           INITIALIZE FP2 REPLACING FUNCTION-POINTER DATA BY FP2
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB3817N2-C.
