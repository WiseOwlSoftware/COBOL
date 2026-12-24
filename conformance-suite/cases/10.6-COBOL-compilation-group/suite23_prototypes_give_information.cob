*>--- conformance-case
*> id: suite23_prototypes_give_information
*> rules: [GR-10.6.3-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:10.6.3 GR1: "Compilation of a program prototype definition or a function prototype definition generates
*> information required for the external repository, as specified in 8.13, External repository."
*> The information is what a later unit needs to activate the element: S23PRTM names both prototypes in its REPOSITORY
*> paragraph and stands before the two definitions. The prototype of S23PRTS says that X is a numeric item of five digits
*> with two decimals and Y one of three digits, so an expression and a literal without decimals are converted to
*> those descriptions in the CALL (§2023:14.9.4.4, §2023:14.8.2.3): 2.25 arrives as 2.25 and not as other digits, 7 as
*> 007. The prototype of S23PRTF says that the function returns three digits: 21 * 2 = 42 is the result of the function in an
*> arithmetic expression, 42 + 1 = 43.
*> Fails if the prototypes leave no information: the names are unknown, or an argument is passed with its own
*> description.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23PRTS IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9(3)V99.
01 Y PIC 9(3).
PROCEDURE DIVISION USING BY REFERENCE X Y.
END PROGRAM S23PRTS.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23PRTF IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING X RETURNING R.
END FUNCTION S23PRTF.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23PRTM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM S23PRTS
    FUNCTION S23PRTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9V9 VALUE 1.5.
01 N PIC 9(3) VALUE 21.
01 W PIC 9(3) VALUE 0.
01 W-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    CALL S23PRTS USING BY CONTENT A * 1.5 BY CONTENT 7
    COMPUTE W = FUNCTION S23PRTF (N) + 1
    MOVE W TO W-E
    DISPLAY "FUNCTION + 1 " W-E
    STOP RUN.
END PROGRAM S23PRTM.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23PRTS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X-E PIC ZZ9.99.
01 Y-E PIC 999B.
LINKAGE SECTION.
01 X PIC 9(3)V99.
01 Y PIC 9(3).
PROCEDURE DIVISION USING BY REFERENCE X Y.
SUB-P.
    MOVE X TO X-E
    MOVE Y TO Y-E
    DISPLAY "X " X-E " Y " Y-E
    GOBACK.
END PROGRAM S23PRTS.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23PRTF.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING X RETURNING R.
FUN-P.
    COMPUTE R = X * 2
    GOBACK.
END FUNCTION S23PRTF.
