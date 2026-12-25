*>--- conformance-case
*> id: pb7934_present_value_dynamic_table
*> rules: [AR-15.3-p7, AR-15.3-p8, 2014-AR-15.3-p7,
*>    2014-AR-15.3-p8]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the text may be read to let a table (ALL) stand only for the argument
*> that a function repeats; that it may stand at argument-1 is the reading of WiseOwl
*> COBOL (D-ALL-SUBSCRIPT-ARGUMENTS).
*> table-all-of-a-dynamic-table-as-the-repeated-argument shows the rules.
*> kb/Work PB7934 - "If the subscript ALL is specified for a
*> dynamic-capacity table, the range of values of the subscript is from 1
*> to the current capacity of the table" (15.3, 2014 and 2023), here as the
*> whole argument list of PRESENT-VALUE: the rate 1 and the amounts 2 and 4,
*> 2 / 2 + 4 / 4 = 2, then a fourth element 8, with 8 / 8 more: 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7934D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D.
   05 A PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
01 P PIC ZZ9.9999.
PROCEDURE DIVISION.
MAIN.
    MOVE 1 TO A(1)
    MOVE 2 TO A(2)
    MOVE 4 TO A(3)
    COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE(A(ALL))
    DISPLAY "THREE=" P
    MOVE 8 TO A(4)
    COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE(A(ALL))
    DISPLAY "FOUR=" P
    STOP RUN.
