*>--- conformance-case
*> id: occurs-capacity-received-by-index-assignment-control
*> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of occurs-capacity-received-by-index-assignment: the same program
*> without C among the receiving items.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2CAPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R.
   05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9 INDEXED BY IX.
01 N PIC 9.
PROCEDURE DIVISION.
MAIN-PARA.
    SET IX TO 3
    SET N TO IX
    DISPLAY "OK"
    STOP RUN.
