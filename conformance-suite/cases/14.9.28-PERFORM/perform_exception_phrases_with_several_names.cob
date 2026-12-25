*>--- conformance-case
*> id: perform_exception_phrases_with_several_names
*> rules: [FMT-14.9.28.2, SR-14.9.28.3-14, SR-14.9.28.3-15]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.28.2, format 3: LOCATION without the optional word WITH, WHEN with more than one exception-name FILE
*> file-name, WHEN EXCEPTION with more than one file-name, and WHEN OTHER EXCEPTION. "WHEN { exception-name-2 FILE
*> file-name-2 }", the braces repeat.
*> Every file is empty, so a READ sets the at end condition.
*> NAMES: no TURN directive is written, so checking for EC-I-O-AT-END comes from the WHEN phrase (GR14: "If LOCATION
*> is specified, that implicit TURN directive contains LOCATION"): the EXCEPTION-LOCATION function has a value. G is
*> the second file of the phrase, and F the first.
*> FILES: G is the second file-name of WHEN EXCEPTION, and F the first.
*> OTHER: EC-USER-B is in no phrase but WHEN OTHER EXCEPTION.
*> Fails if one of the forms is refused, or if the phrase holds for the first name only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRFNAMES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "prfnamef.dat" FILE STATUS IS SF.
    SELECT G ASSIGN TO "prfnameg.dat" FILE STATUS IS SG.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-R PIC X(3).
FD G.
01 G-R PIC X(3).
WORKING-STORAGE SECTION.
01 SF PIC XX.
01 SG PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F G
    CLOSE F G
    OPEN INPUT F G
    PERFORM LOCATION
        READ G
    WHEN EC-I-O-AT-END FILE F EC-I-O-AT-END FILE G
        DISPLAY "NAMES G " SG
        IF FUNCTION EXCEPTION-LOCATION = SPACES DISPLAY "NO LOCATION" ELSE DISPLAY "LOCATION" END-IF
    WHEN OTHER EXCEPTION
        DISPLAY "WRONG"
    END-PERFORM
    PERFORM
        READ F
    WHEN EC-I-O-AT-END FILE F EC-I-O-AT-END FILE G
        DISPLAY "NAMES F " SF
    WHEN OTHER EXCEPTION
        DISPLAY "WRONG"
    END-PERFORM
    CLOSE F G
    OPEN INPUT F G
    >>TURN EC-I-O EC-USER-B CHECKING ON
    PERFORM
        READ G
    WHEN EXCEPTION F G
        DISPLAY "FILES G " SG
    WHEN OTHER EXCEPTION
        DISPLAY "WRONG"
    END-PERFORM
    PERFORM
        READ F
    WHEN EXCEPTION F G
        DISPLAY "FILES F " SF
    WHEN OTHER EXCEPTION
        DISPLAY "WRONG"
    END-PERFORM
    CLOSE F G
    PERFORM
        RAISE EXCEPTION EC-USER-B
    WHEN EC-USER-A
        DISPLAY "WRONG"
    WHEN OTHER EXCEPTION
        DISPLAY "OTHER"
    END-PERFORM
    STOP RUN.
