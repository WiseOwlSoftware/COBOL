*>--- conformance-case
*> id: returned_value_is_a_temporary_item_of_the_function_type
*> rules: [RV-15.4-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.4: "The evaluation of a function produces a returned value
*> in a temporary elementary data item", and "The type of a function
*> identifies the type of the returned value". So an argument keeps its
*> content (KEPT), and the receiving item may be the argument: REVERSE
*> of abcd in the same item gives dcba (SAME). An alphanumeric value is
*> reference modified, an integer one is a subscript, a numeric one is
*> an operand with its fraction, a boolean one is an operand of B-NOT,
*> and a national one is compared with a national literal.
*> The greatest length of a returned value is the implementor's to
*> specify, so no line shows the condition it sets.
*> Fails if a function works in the storage of its argument, or if a
*> value has another type.
IDENTIFICATION DIVISION.
PROGRAM-ID. TEMPITEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "abcd".
01 Y PIC X(4).
01 T VALUE "PQR".
  05 C PIC X OCCURS 3 TIMES.
01 E PIC -9.99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION UPPER-CASE(X) TO Y
    DISPLAY "KEPT " X " " Y
    MOVE FUNCTION REVERSE(X) TO X
    DISPLAY "SAME " X
    MOVE FUNCTION UPPER-CASE("xyz") (2:1) TO Y
    DISPLAY "ALPHANUMERIC " Y
    DISPLAY "INTEGER " C(FUNCTION INTEGER(2.9))
    COMPUTE E = FUNCTION ABS(-2.25) * 2
    DISPLAY "NUMERIC " E
    IF B-NOT FUNCTION BOOLEAN-OF-INTEGER(5 4) = B"1010"
        DISPLAY "BOOLEAN" ELSE DISPLAY "BOOLEAN WRONG" END-IF
    IF FUNCTION NATIONAL-OF("ab") = N"ab"
        DISPLAY "NATIONAL" ELSE DISPLAY "NATIONAL WRONG" END-IF
    STOP RUN.
