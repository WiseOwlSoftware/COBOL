*>--- conformance-case
*> id: class-condition-on-a-group-with-dynamic-capacity-table-control
*> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of class-condition-on-a-group-with-dynamic-capacity-table: the
*> item of the class condition is the alphanumeric item in the group.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCDTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V.
    02 VX PIC X(3) VALUE "012".
    02 VT PIC X OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 5.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "3" TO VT(1)
    IF VX IS NUMERIC DISPLAY "NUMERIC" END-IF
    STOP RUN.
