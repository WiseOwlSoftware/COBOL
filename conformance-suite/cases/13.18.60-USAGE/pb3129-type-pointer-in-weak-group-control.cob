*>--- conformance-case
*> id: pb3129-type-pointer-in-weak-group-control
*> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
*>    2002-SR-13.16.58.2-13]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb3129-type-pointer-in-weak-group: the item with the type
*> stands at level 1, not in the group.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3129NEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PT IS TYPEDEF USAGE PROGRAM-POINTER.
01 A TYPE PT.
01 G.
   05 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
