*>--- conformance-case
*> id: pb8-refmod-of-refmod-function-control
*> rules: [SR-8.4.3.3.3-3, 2014-SR-8.4.2.3.2-3,
*>    2002-SR-8.4.2.3.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb8-refmod-of-refmod-function:
*> the function-identifier has one reference modifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGSR3FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("abcdefgh") (3:2) TO T
           DISPLAY T
           STOP RUN.
