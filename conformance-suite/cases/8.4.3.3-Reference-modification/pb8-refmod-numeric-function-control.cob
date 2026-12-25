*>--- conformance-case
*> id: pb8-refmod-numeric-function-control
*> rules: [SR-8.4.3.3.3-2, 2014-SR-8.4.2.3.2-2,
*>    2002-SR-8.4.2.3.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb8-refmod-numeric-function:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGNUM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
            MOVE FUNCTION UPPER-CASE("AB") (1:2) TO T
            DISPLAY T
            STOP RUN.
