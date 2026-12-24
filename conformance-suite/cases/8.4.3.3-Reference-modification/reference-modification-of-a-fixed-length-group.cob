*>--- conformance-case
*> id: reference-modification-of-a-fixed-length-group
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of pb7726-refmod-variable-length-group: the group whose positions are moved has items of fixed length only.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8RG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F.
   05 A PIC X(4) VALUE "ABCD".
01 G.
   05 V PIC X DYNAMIC LENGTH LIMIT IS 4.
01 T PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "WXYZ" TO V.
    MOVE F(1:2) TO T.
    DISPLAY T.
    STOP RUN.
