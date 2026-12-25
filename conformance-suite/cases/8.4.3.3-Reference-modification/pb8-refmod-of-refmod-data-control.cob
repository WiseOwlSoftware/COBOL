*>--- conformance-case
*> id: pb8-refmod-of-refmod-data-control
*> rules: [SR-8.4.3.3.3-3, 2014-SR-8.4.2.3.2-3,
*>    2002-SR-8.4.2.3.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb8-refmod-of-refmod-data:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGSR3D-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "ABCDEFGHIJ".
       01 T PIC X(2).
       PROCEDURE DIVISION.
            MOVE A (3:4) TO T
            DISPLAY T
            STOP RUN.
