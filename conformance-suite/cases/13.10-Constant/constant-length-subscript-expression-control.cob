*>--- conformance-case
*> id: constant-length-subscript-expression-control
*> rules: [2014-SR-13.10.2-3, SR-13.10.3-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of constant-length-subscript-expression: the subscript is the literal 2. E has 3 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLSUBXC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X(3) OCCURS 4.
01 K CONSTANT AS LENGTH OF E (2).
01 N PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    MOVE K TO N
    IF N = 3 DISPLAY "K IS 3" ELSE DISPLAY "K IS NOT 3" END-IF
    STOP RUN.
