*>--- conformance-case
*> id: boolean_of_integer_is_a_boolean_operand
*> rules: [2002-RV-15.5-T22.6, 2014-RV-15.6-T22.6, RV-15.6-T21.7,
*>    2002-RV-15.5-T22.30, 2014-RV-15.6-T22.35, RV-15.6-T21.39]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5): BOOLEAN-
*> OF-INTEGER has type "Bool", "A boolean item representing the binary
*> value equivalent of the numeric value in argument-1", and INTEGER-OF-
*> BOOLEAN type "Int".
*> A boolean operator takes boolean operands only, so a compiler that types
*> the first function numeric or alphanumeric refuses the program. 13 in 4
*> positions is B"1101"; and B"0110" of it is B"0100", 4; or B"0010" of it
*> is B"1111", 15; its exclusive or with 6 is B"1011", 11. MOD takes
*> integers, so INTEGER-OF-BOOLEAN is an integer function: 4, 15 and 11
*> modulo 8 are 4, 7 and 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABBOO02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(4) USAGE DISPLAY.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE B = FUNCTION BOOLEAN-OF-INTEGER(13 4) B-AND B"0110"
    MOVE FUNCTION MOD(FUNCTION INTEGER-OF-BOOLEAN(B) 8) TO E
    DISPLAY "AND " E
    COMPUTE B = B"0010" B-OR FUNCTION BOOLEAN-OF-INTEGER(13 4)
    MOVE FUNCTION MOD(FUNCTION INTEGER-OF-BOOLEAN(B) 8) TO E
    DISPLAY "OR " E
    COMPUTE B = FUNCTION BOOLEAN-OF-INTEGER(13 4)
        B-XOR FUNCTION BOOLEAN-OF-INTEGER(6 4)
    MOVE FUNCTION MOD(FUNCTION INTEGER-OF-BOOLEAN(B) 8) TO E
    DISPLAY "XOR " E
    STOP RUN.
