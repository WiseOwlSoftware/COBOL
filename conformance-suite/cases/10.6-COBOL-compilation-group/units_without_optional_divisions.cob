*>--- conformance-case
*> id: units_without_optional_divisions
*> rules: [FMT-10.6.1, 2014-FMT-10.6.1, 2002-FMT-10.5.1,
*>    GR-8.4.3.2.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:10.6.1 (§2014:10.6.1, §2002:10.5.1) prints in brackets, for each kind of source unit, the IDENTIFICATION
*> DIVISION header, the environment division, the data division and the procedure division.
*>  - The program prototype UWDPP is its PROGRAM-ID paragraph and its end marker.
*>  - The function prototype UWDFP begins with FUNCTION-ID, and it has an environment division: its DECIMAL-POINT
*>    clause is one that a prototype may have (§2023:10.6.2 SR4 c).
*>  - The program UWDNO is its PROGRAM-ID paragraph and its end marker. When there are no procedure division statements
*>    in a program, "an implicit GOBACK statement without any optional phrases is executed" (§2023:14.6.3), so the CALL
*>    returns and BACK is displayed.
*> Fails if a compiler requires one of these divisions, or refuses the environment division of a function prototype.
IDENTIFICATION DIVISION.
PROGRAM-ID. UWDPP IS PROTOTYPE.
END PROGRAM UWDPP.
FUNCTION-ID. UWDFP IS PROTOTYPE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9V9.
PROCEDURE DIVISION RETURNING R.
END FUNCTION UWDFP.
IDENTIFICATION DIVISION.
PROGRAM-ID. UWDMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM UWDPP
    FUNCTION UWDFP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9.9.
PROCEDURE DIVISION.
MAIN-P.
    CALL UWDPP
    MOVE FUNCTION UWDFP TO W
    DISPLAY "FUNCTION " W
    CALL "UWDNO"
    DISPLAY "BACK"
    STOP RUN.
END PROGRAM UWDMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. UWDPP.
PROCEDURE DIVISION.
P-P.
    DISPLAY "PROGRAM"
    GOBACK.
END PROGRAM UWDPP.
IDENTIFICATION DIVISION.
FUNCTION-ID. UWDFP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9V9.
PROCEDURE DIVISION RETURNING R.
F-P.
    MOVE 2,5 TO R
    GOBACK.
END FUNCTION UWDFP.
IDENTIFICATION DIVISION.
PROGRAM-ID. UWDNO.
END PROGRAM UWDNO.
