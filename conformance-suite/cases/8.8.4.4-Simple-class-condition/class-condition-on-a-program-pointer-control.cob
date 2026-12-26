*>--- conformance-case
*> id: class-condition-on-a-program-pointer-control
*> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of class-condition-on-a-program-pointer: the item of the class
*> condition is alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCPPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
01 X PIC X(3) VALUE "012".
PROCEDURE DIVISION.
MAIN-P.
    SET PP TO NULL
    IF X IS NUMERIC DISPLAY "NUMERIC" END-IF
    STOP RUN.
