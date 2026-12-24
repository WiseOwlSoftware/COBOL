*>--- conformance-case
*> id: SR-10_7_3-9
*> rules: [SR-10.7.3-9]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:10.7.3 SR9: "Function-prototype-name-1 shall be identical to the function-prototype-name declared in the
*> corresponding FUNCTION-ID paragraph."
*> The end marker of the prototype has its name, S23EMFP, and not the externalized name that the AS phrase gives to it; the
*> marker of the definition after it has the definition's own name. Each marker ends its unit, so the program that
*> follows uses the prototype to activate the function: 21 * 2 = 42. The refused side is shown by the flag test
*> pb988-end-function-prototype-name-mismatch.
*> Fails if the marker of a prototype with an AS phrase must have the other name, or if it does not end the
*> prototype.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23EMFP AS "S23EMFD" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING X RETURNING R.
END FUNCTION S23EMFP.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23EMFD AS "S23EMFD".
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING X RETURNING R.
    COMPUTE R = X * 2
    GOBACK.
END FUNCTION S23EMFD.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAINP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION S23EMFP AS "S23EMFD".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-N PIC 9(4) VALUE 21.
01 WS-R PIC ZZZ9.
PROCEDURE DIVISION.
    MOVE FUNCTION S23EMFP (WS-N) TO WS-R
    DISPLAY "RESULT " WS-R
    STOP RUN.
END PROGRAM MAINP.
