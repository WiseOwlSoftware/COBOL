*>--- conformance-case
*> id: goback_in_declarative_2023
*> rules: [SR-14.9.18.3-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.18.3 SR1 keeps GOBACK out of a declarative procedure whose USE statement has the GLOBAL phrase. This USE
*> statement has none, so the GOBACK in its procedure is allowed, and it returns to the calling program. The procedure is
*> executed for the at end condition of a READ statement without the AT END phrase.
*> Fails if the compiler refuses the GOBACK, or if the called program goes on after the READ.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBDECL23.
PROCEDURE DIVISION.
MAIN-P.
    CALL "GOBDECL23S"
    DISPLAY "RETURNED"
    STOP RUN.
END PROGRAM GOBDECL23.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBDECL23S.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "gobdecl.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-F SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D-F-P.
    DISPLAY "USE " ST
    GOBACK.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY "GOES ON"
    GOBACK.
END PROGRAM GOBDECL23S.
