*>--- conformance-case
*> id: table_exception_functions
*> rules: [2002-RV-15.5-T22.18, 2014-RV-15.6-T22.19, RV-15.6-T21.22,
*>    2002-RV-15.5-T22.19, 2014-RV-15.6-T22.20, RV-15.6-T21.23,
*>    2002-RV-15.5-T22.21, 2014-RV-15.6-T22.22, RV-15.6-T21.25,
*>    2002-RV-15.5-T22.22, 2014-RV-15.6-T22.23, RV-15.6-T21.26,
*>    2002-RV-15.5-T22.20, 2014-RV-15.6-T22.21, RV-15.6-T21.24, 2002-GR-14.5.12.1-p2,
*>    2014-GR-14.6.12.1-p2, GR-14.6.13.1.1-p3]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5):
*> EXCEPTION-FILE, EXCEPTION-LOCATION and EXCEPTION-STATEMENT have type
*> "Anum", EXCEPTION-FILE-N and EXCEPTION-LOCATION-N type "Nat". NATIONAL-
*> OF takes no national argument (§2023:15.66.3 AR1) and DISPLAY-OF a
*> national one only (§2023:15.26.3 AR1), so a compiler that gives one of
*> them the other type refuses the program.
*> The values: the read past the end of the file gives I-O status 10, and
*> the file-name follows "as specified in the SELECT clause" (§2023:15.28.4
*> RV1c). The size error of the ADD statement, with checking and its
*> LOCATION phrase, gives the name of the statement and a location that
*> begins with the program-name, "; " and the paragraph-name. A compiler
*> that keeps the last exception for one of the two types only prints 00 or
*> a space for the other.
>>TURN EC-I-O EC-SIZE CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. TABEXC02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ENDFILE ASSIGN TO "tabexc02.dat".
DATA DIVISION.
FILE SECTION.
FD ENDFILE.
01 ENDREC PIC X(5).
WORKING-STORAGE SECTION.
01 N1 PIC 9 VALUE 9.
01 X PIC X(80).
PROCEDURE DIVISION.
DECLARATIVES.
F SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON ENDFILE.
F-P.
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(FUNCTION EXCEPTION-FILE))
        TO X
    DISPLAY "FILE " X (1:9)
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N) TO X
    DISPLAY "FILE-N " X (1:9).
S SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
S-P.
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION EXCEPTION-STATEMENT)) TO X
    DISPLAY "STATEMENT " X (1:31)
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION EXCEPTION-LOCATION)) TO X
    DISPLAY "LOCATION " X (1:17)
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO X
    DISPLAY "LOCATION-N " X (1:17)
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT ENDFILE
    CLOSE ENDFILE
    OPEN INPUT ENDFILE
    READ ENDFILE
    CLOSE ENDFILE.
TOO-BIG.
    ADD 1 TO N1
    DISPLAY "NOT REACHED"
    STOP RUN.
