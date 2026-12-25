*>--- conformance-case
*> id: pb847-function-pointer-no-parentheses-control
*> rules: [SR-8.4.3.2.3-5, 2014-FMT-8.4.2.2.1,
*>    2014-SR-8.4.2.2.2-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb847-function-pointer-no-parentheses:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBZ847N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           DISPLAY "OK"
           GOBACK.
       END FUNCTION PBZ847N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB847N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBZ847N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FZ USAGE FUNCTION-POINTER TO PBZ847N.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
       MAIN.
           SET FZ TO ADDRESS OF FUNCTION PBZ847N
    COMPUTE R = FUNCTION FZ()
           STOP RUN.
       END PROGRAM PB847N1.
