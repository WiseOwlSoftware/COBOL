*>--- conformance-case
*> id: call_literal_by_value_2023
*> rules: [SR-14.9.4.3-23]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.4.3 SR23: "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase, literal-2
*> shall be a numeric literal." The numeric literals are taken where the CALL has the phrase, where the formal parameter has it
*> and where both have it, and a literal that is not numeric where neither has it.
*> Fails if the compiler refuses one of the CALL statements or if a literal's value does not reach the called program.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITVAL23.
PROCEDURE DIVISION.
MAIN-P.
    CALL "LITVAL23V" AS NESTED USING BY VALUE 7
    CALL "LITVAL23V" AS NESTED USING -12
    CALL "LITVAL23V" AS NESTED USING BY VALUE 1.5
    CALL "LITVAL23C" AS NESTED USING "abc"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITVAL23V.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -99.9.
LINKAGE SECTION.
01 L PIC S99V9.
PROCEDURE DIVISION USING BY VALUE L.
    MOVE L TO E
    DISPLAY "V" E
    GOBACK.
END PROGRAM LITVAL23V.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITVAL23C.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(3).
PROCEDURE DIVISION USING L.
    DISPLAY "C " L
    GOBACK.
END PROGRAM LITVAL23C.
END PROGRAM LITVAL23.
