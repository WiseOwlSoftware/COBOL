*>--- conformance-case
*> id: pb8351_condition_of_a_function_pointer_argument
*> rules: [GR-8.4.3.2.4-6, 2014-GR-8.4.2.2.3-6, DOC-A.1-31]
*> accept: {from: 2014}
*> source-format: free
*>---
*> kb/Work PB8351, determination D-FUNCTION-NOT-ACTIVATED. The rule of
*> pb8351_condition_of_an_argument_s_own_content, "If an exception condition
*> exists, no function is activated" (2023:8.4.3.2.4 GR6a, 2014:8.4.2.2.3
*> GR6a), for a function activated through a function-pointer. B is a character
*> with no one-byte image (DOC-A.1-31), so the first reference activates
*> nothing and X keeps 0; without the condition the function returns 6.
IDENTIFICATION DIVISION.
FUNCTION-ID. FP8351.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 999.
01 R PIC 999.
PROCEDURE DIVISION USING N RETURNING R.
P1.
    DISPLAY "  ACTIVATED"
    MOVE N TO R
    GOBACK.
END FUNCTION FP8351.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8351P.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION FP8351.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X.
01 V REDEFINES G.
   05 B BINARY-CHAR UNSIGNED.
01 FP USAGE FUNCTION-POINTER TO FP8351.
01 X PIC 999 VALUE 0.
01 XE PIC X(3).
PROCEDURE DIVISION.
MP.
    SET FP TO ADDRESS OF FUNCTION FP8351
    >>TURN EC-DATA-CONVERSION CHECKING ON
    MOVE "€" TO GA
    DISPLAY "CONDITION"
    MOVE FUNCTION FP (B + 1) TO X
    MOVE X TO XE DISPLAY "  X=" XE
    MOVE X"05" TO GA
    DISPLAY "NO CONDITION"
    MOVE FUNCTION FP (B + 1) TO X
    MOVE X TO XE DISPLAY "  X=" XE
    STOP RUN.
END PROGRAM PB8351P.
