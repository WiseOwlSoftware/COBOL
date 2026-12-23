*>--- conformance-case
*> id: pb8076_names_spelled_like_functions
*> rules: [SR-8.3.2.1-5, SR-13.10.3-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---

*> §2023:8.3.2.1 SR5: "Intrinsic-function-names may be used as user-defined words". PI, E and WHEN-COMPILED are functions a reference
*> without arguments could name, and here a GLOBAL constant-name, an index-name and a symbolic-character, in each position that takes
*> one: arithmetic, a relation, a subscript, DISPLAY and PERFORM TIMES, and the constant in a contained program (§2023:13.10.3 SR2). An
*> implementation that reads the function refuses the program or displays 3.14.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8076NM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS WHEN-COMPILED IS 66.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PI CONSTANT GLOBAL AS 3.
01 T. 05 TE PIC X(2) OCCURS 5 INDEXED BY E.
01 R PIC 99.
PROCEDURE DIVISION.
    MOVE "aabbccddee" TO T
    SET E TO 2
    COMPUTE R = PI + 1 DISPLAY R
    IF R > PI DISPLAY "MORE" END-IF
    IF E = 2 DISPLAY "TWO" END-IF
    DISPLAY TE(PI) TE(E) PI WHEN-COMPILED
    MOVE 0 TO R PERFORM PI TIMES ADD 1 TO R END-PERFORM DISPLAY R
    CALL "PB8076NC"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8076NC.
PROCEDURE DIVISION.
    DISPLAY PI
    GOBACK.
END PROGRAM PB8076NC.
END PROGRAM PB8076NM.
