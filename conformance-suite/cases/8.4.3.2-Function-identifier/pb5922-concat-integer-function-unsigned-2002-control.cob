*>--- conformance-case
*> id: pb5922-concat-integer-function-unsigned-2002-control
*> rules: [SR-8.4.3.2.3-12]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> pb5922-concat-integer-function-unsigned-2002:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922U02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
            MOVE FUNCTION CONCAT("3" "A") TO W
            DISPLAY W
            STOP RUN.
