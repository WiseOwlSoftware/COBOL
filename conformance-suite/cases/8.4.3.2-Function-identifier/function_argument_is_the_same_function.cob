*>--- conformance-case
*> id: function_argument_is_the_same_function
*> rules: [2002-GR-8.4.2.2.3-2, 2014-GR-8.4.2.2.3-2, GR-8.4.3.2.4-2,
*>    2002-GR-8.4.2.2.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.3.2.4 GR2 (§2014:8.4.2.2.3 GR2, §2002:8.4.2.2.3 GR2): "There is no restriction preventing the
*> function referenced in evaluating an argument from being the same function as that for which the argument is
*> specified."
*> FANSAME returns twice its first argument plus its second, and displays both. The inner references are
*> evaluated from left to right: (1 2) is 4 and (2 1) is 5, and (4 5) is 13. FUNCTION MOD of MOD(17 10) = 7 and
*> MOD(23 20) = 3 is 1.
*> A compiler with one storage area for the arguments or the result of all activations loses 4 or gives (5 5);
*> one that evaluates from right to left displays 2 1 first.
IDENTIFICATION DIVISION.
FUNCTION-ID. FANSAME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AE PIC Z9.
01 BE PIC Z9.
LINKAGE SECTION.
01 A PIC 99.
01 B PIC 99.
01 R PIC 99.
PROCEDURE DIVISION USING A B RETURNING R.
P1.
    MOVE A TO AE
    MOVE B TO BE
    DISPLAY "ARGUMENTS " AE BE
    COMPUTE R = A * 2 + B
    GOBACK.
END FUNCTION FANSAME.
IDENTIFICATION DIVISION.
PROGRAM-ID. FANMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION FANSAME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N1 PIC 99 VALUE 1.
01 N2 PIC 99 VALUE 2.
01 E PIC Z9.
PROCEDURE DIVISION.
M1.
    MOVE FUNCTION FANSAME(FUNCTION FANSAME(N1 N2) FUNCTION FANSAME(N2 N1)) TO E
    DISPLAY "USER FUNCTION " E
    MOVE FUNCTION MOD(FUNCTION MOD(17 10) FUNCTION MOD(23 20)) TO E
    DISPLAY "INTRINSIC FUNCTION " E
    STOP RUN.
END PROGRAM FANMAIN.
