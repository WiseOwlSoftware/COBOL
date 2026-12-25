*>--- conformance-case
*> id: user-function-second-argument-of-another-class
*> rules: [SR-8.4.3.2.3-8, SR-8.4.3.2.3-13, 2014-SR-8.4.2.2.2-8,
*>    2014-SR-8.4.2.2.2-13, 2002-SR-8.4.2.2.2-6,
*>    2002-SR-8.4.2.2.2-11]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The function and its formal parameters are described in the
*>    compilation group, so the text shows that the argument does not
*>    conform"}
*> control: user-function-second-argument-of-another-class-control
*> source-format: free
*>---
*> The arguments of a user-defined function follow the rules of
*> conformance for parameters (§2023:8.4.3.2.3 SR8 and SR13,
*> §2014:8.4.2.2.2 SR8 and SR13, §2002:8.4.2.2.2 SR6 and SR11). The first
*> argument conforms. The second, X4 of class alphanumeric, is passed by
*> reference to P2 PIC 9(4), where the argument and the formal parameter
*> of a function shall have the same PICTURE (§2023:14.8.2.3.2,
*> §2014:14.8.1.2.1, §2002:14.7.1.2.1).
*> Fails if only the first argument is checked.
IDENTIFICATION DIVISION.
FUNCTION-ID. FTWOB.
DATA DIVISION.
LINKAGE SECTION.
01 P1 PIC 9(4).
01 P2 PIC 9(4).
01 R PIC X(8).
PROCEDURE DIVISION USING BY REFERENCE P1 P2 RETURNING R.
MAIN-P.
    STRING P1 P2 DELIMITED BY SIZE INTO R
    GOBACK.
END FUNCTION FTWOB.
IDENTIFICATION DIVISION.
PROGRAM-ID. FTWOMB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION FTWOB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N4 PIC 9(4) VALUE 41.
01 M4 PIC 9(4) VALUE 7.
01 X4 PIC X(4) VALUE "0007".
01 E PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FTWOB(N4 X4) TO E *> <<
    DISPLAY E
    MOVE X4 TO E
    STOP RUN.
END PROGRAM FTWOMB.
