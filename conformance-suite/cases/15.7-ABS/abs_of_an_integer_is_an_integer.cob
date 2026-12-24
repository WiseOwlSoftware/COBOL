*>--- conformance-case
*> id: abs_of_an_integer_is_an_integer
*> rules: [RV-15.7.1-T1.1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.7.1: ABS of an integer argument is of type integer. So it
*> stands where an integer is required: as the argument of FACTORIAL
*> (§2023:15.36.3 AR1), as a subscript, and as the leftmost position
*> and the length of a reference modifier. FACTORIAL(3) is 6; the third
*> entry of ABCDE is C; two characters from the second are BC.
*> Fails if the function is of type numeric: FACTORIAL takes no such
*> argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSINT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9 VALUE -3.
01 M PIC S9 VALUE -2.
01 T VALUE "ABCDE".
  05 C PIC X OCCURS 5 TIMES.
01 E PIC -9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION FACTORIAL(FUNCTION ABS(N))
    DISPLAY "FACTORIAL " E
    DISPLAY "SUBSCRIPT " C(FUNCTION ABS(N))
    DISPLAY "MODIFIER  " T(FUNCTION ABS(M):FUNCTION ABS(M))
    COMPUTE E = FUNCTION ABS(N)
    DISPLAY "VALUE     " E
    STOP RUN.
