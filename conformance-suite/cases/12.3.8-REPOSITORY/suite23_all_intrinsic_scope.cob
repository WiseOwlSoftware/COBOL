*>--- conformance-case
*> id: suite23_all_intrinsic_scope
*> rules: [SR-12.3.8.3-13, GR-12.3.8.4-14, 2002-SR-12.2.7.2-13,
*>    2014-SR-12.3.7.2-13, 2002-GR-12.2.7.3-14,
*>    2014-GR-12.3.7.3-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.8.3 SR13: "If ALL is specified in the intrinsic format of the function-specifier, none of the names of the intrinsic
*> functions may be specified as a user-defined word within the scope of this REPOSITORY paragraph."
*> S23ALLA specifies ALL: MAX, MIN, ABS, MOD and UPPER-CASE are functions without the word FUNCTION in it and in the contained
*> program S23ALLB. A user-defined word that has the name of a function as a part only, MAX-1, or that names no
*> function, stays one. The separate program S23ALLC is outside the scope, and it has data-names, a paragraph-name and a
*> condition-name that are names of functions. The refused side is shown by the flag tests
*> pb1083-all-intrinsic-2023-names and pb1744-parameter-name-intrinsic.
*> Fails if a function needs the word FUNCTION in the scope, or if a name of a function is refused as a user-defined word
*> outside the scope.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ALLA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 MAX-1 PIC 9 VALUE 7.
01 T PIC X(3) VALUE "xyz".
01 R PIC X(3) VALUE SPACES.
01 RES PIC 99B.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE RES = MAX (MIN (MAX-1, 9), ABS (-5), MOD (11, 4))
    DISPLAY "FOUR FUNCTIONS " RES
    MOVE UPPER-CASE (T) TO R
    DISPLAY "UPPER-CASE " R
    CALL "S23ALLB"
    CALL "S23ALLC"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ALLB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RES PIC 99B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE RES = MIN (12, 14)
    DISPLAY "CONTAINED " RES
    GOBACK.
END PROGRAM S23ALLB.
END PROGRAM S23ALLA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ALLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 MAX PIC 9 VALUE 3.
    88 MIN VALUE 3.
01 ABS PIC 9 VALUE 5.
01 RES PIC 99B.
PROCEDURE DIVISION.
SUB-P.
    PERFORM MOD
    DISPLAY "OUTSIDE " RES
    IF MIN DISPLAY "CONDITION-NAME" ELSE DISPLAY "NO CONDITION-NAME" END-IF
    GOBACK.
MOD.
    COMPUTE RES = MAX + ABS + FUNCTION MOD (11, 4).
END PROGRAM S23ALLC.
