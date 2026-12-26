*>--- conformance-case
*> id: unstring-group-with-a-dynamic-table-control
*> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of unstring-group-with-a-dynamic-table: the operand is the group F of fixed length, beside the group V.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12UDTK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V.
    05 VT PIC X OCCURS DYNAMIC CAPACITY IN VC FROM 5 TO 8.
01 F.
    05 FT PIC X OCCURS 5.
01 A PIC X(4).
01 B PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB,CD" TO F
    UNSTRING F DELIMITED BY "," INTO A B
    DISPLAY A "|" B
    STOP RUN.
