*>--- conformance-case
*> id: pb9185-negative-zero-literal-in-compute-control
*> rules: [SR-8.3.3.3.3-4, 2014-SR-8.3.1.2.2.2-4,
*>    2002-SR-8.3.1.2.2.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb9185-negative-zero-literal-in-compute:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9185B-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC S9(5)V9(3) VALUE 1.
PROCEDURE DIVISION.
MAIN.
    COMPUTE D = 0.0E0
    DISPLAY "OK"
    STOP RUN.
