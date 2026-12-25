*>--- conformance-case
*> id: table_integer_functions_of_2023
*> rules: [RV-15.6-T21.31, RV-15.6-T21.77, RV-15.6-T21.52]
*> accept: {from: 2023}
*> source-format: free
*>---
*> Table 21 of §2023:15.6: FIND-STRING has "Int" in the 'type' column,
*> which "defines the type of the function", and SMALLEST-ALGEBRAIC of an
*> integer item is an integer function, as SUM of integers is. FACTORIAL
*> takes an integer, and "A numeric function shall not be specified where
*> an integer operand is required" (§2023:8.4.3.2.3 SR11), so a compiler
*> that types one of them numeric refuses the program. The c stands at 3,
*> and 3! = 6; the smallest positive integer is 1, and (1 + 3)! = 24.
*> The 'arguments' column of LOWEST-ALGEBRAIC lists Nat1: the item -99 of
*> usage national is numeric-edited, and its lowest value is -99.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABINT23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N3 PIC 9(3) VALUE 0.
01 NE PIC -99 USAGE NATIONAL.
01 E PIC ZZZZZ9.
01 D PIC -99.999.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FACTORIAL(FUNCTION FIND-STRING("abcd" "c")) TO E
    DISPLAY "FIND-STRING       =" E
    MOVE FUNCTION FACTORIAL(
        FUNCTION SUM(FUNCTION SMALLEST-ALGEBRAIC(N3) 3)) TO E
    DISPLAY "SMALLEST-ALGEBRAIC=" E
    MOVE FUNCTION LOWEST-ALGEBRAIC(NE) TO D
    DISPLAY "LOWEST OF NATIONAL -99=" D
    STOP RUN.
