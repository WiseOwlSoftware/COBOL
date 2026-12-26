*>--- conformance-case
*> id: dynamic-length-with-occurs-control
*> rules: [SR-13.16.3-18, 2014-SR-13.16.2-18]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of dynamic-length-with-occurs: the OCCURS clause is in the
*> entry of the group above the dynamic-length item. Each occurrence has a
*> length of its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BDLOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC Z9.
01 G.
    05 TG OCCURS 2.
        10 T PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO T(1)
    MOVE "C" TO T(2)
    COMPUTE L = FUNCTION LENGTH(T(1))
    DISPLAY L
    COMPUTE L = FUNCTION LENGTH(T(2))
    DISPLAY L
    STOP RUN.
