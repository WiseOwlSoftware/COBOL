*>--- conformance-case
*> id: user-function-second-argument-of-another-class-control
*> rules: [SR-8.4.3.2.3-8, SR-8.4.3.2.3-13, 2014-SR-8.4.2.2.2-8,
*>    2014-SR-8.4.2.2.2-13, 2002-SR-8.4.2.2.2-6,
*>    2002-SR-8.4.2.2.2-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of user-function-second-argument-of-another-class: both
*> arguments have the PICTURE of their formal parameters. The function
*> returns the digits of the first and then those of the second.
IDENTIFICATION DIVISION.
FUNCTION-ID. FTWOC.
DATA DIVISION.
LINKAGE SECTION.
01 P1 PIC 9(4).
01 P2 PIC 9(4).
01 R PIC X(8).
PROCEDURE DIVISION USING BY REFERENCE P1 P2 RETURNING R.
MAIN-P.
    STRING P1 P2 DELIMITED BY SIZE INTO R
    GOBACK.
END FUNCTION FTWOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. FTWOMC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION FTWOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N4 PIC 9(4) VALUE 41.
01 M4 PIC 9(4) VALUE 7.
01 X4 PIC X(4) VALUE "0007".
01 E PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FTWOC(N4 M4) TO E
    DISPLAY E
    MOVE X4 TO E
    STOP RUN.
END PROGRAM FTWOMC.
