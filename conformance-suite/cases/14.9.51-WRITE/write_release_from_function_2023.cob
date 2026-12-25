*>--- conformance-case
*> id: write_release_from_function_2023
*> rules: [SR-14.9.51.3-11, SR-14.9.32.3-2, SR-14.9.51.3-4, 2014-SR-14.9.30.2-2,
*>    2014-SR-14.9.47.2-4, 2014-SR-14.9.47.2-11]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:14.9.51.3 SR11: "If identifier-1 references a function and the FILE phrase is not specified, identifier-1 shall
*> reference an alphanumeric, boolean, or national function." §2023:14.9.32.3 SR2: "If identifier-1 is a function-identifier, it
*> shall reference an alphanumeric or national function."
*> SR4 of the WRITE statement, "If identifier-1 is a function-identifier, it shall reference an alphanumeric or national
*> function", holds for every WRITE, so the two rules together leave the alphanumeric and national functions, and a boolean
*> function is not here. WRITE and RELEASE each take one of both classes, and the records are read back; the national ones are
*> compared in the program.
*> Fails if the compiler refuses one of the functions, or if a record does not hold the function's result.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRRELFN23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "wrrelfa.dat".
    SELECT FN ASSIGN TO "wrrelfn.dat".
    SELECT SA ASSIGN TO "wrrelsa.dat".
    SELECT SN ASSIGN TO "wrrelsn.dat".
DATA DIVISION.
FILE SECTION.
FD FA.
01 FA-REC PIC X(4).
FD FN.
01 FN-REC PIC N(4).
SD SA.
01 SA-REC.
   05 SA-K PIC 9.
   05 SA-T PIC X(3).
SD SN.
01 SN-REC GROUP-USAGE NATIONAL.
   05 SN-K PIC 9 USAGE NATIONAL.
   05 SN-T PIC N(3).
WORKING-STORAGE SECTION.
01 WA PIC X(4) VALUE "1abc".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FA
    WRITE FA-REC FROM FUNCTION UPPER-CASE(WA)
    CLOSE FA
    OPEN INPUT FA
    READ FA
    DISPLAY "ALPHANUMERIC " FA-REC
    CLOSE FA
    OPEN OUTPUT FN
    WRITE FN-REC FROM FUNCTION NATIONAL-OF(WA)
    CLOSE FN
    OPEN INPUT FN
    READ FN
    IF FN-REC = N"1abc" DISPLAY "NATIONAL WHOLE" ELSE DISPLAY "NATIONAL WRONG" END-IF
    CLOSE FN
    SORT SA ON ASCENDING KEY SA-K INPUT PROCEDURE IS IN-A OUTPUT PROCEDURE IS OUT-A
    SORT SN ON ASCENDING KEY SN-K INPUT PROCEDURE IS IN-N OUTPUT PROCEDURE IS OUT-N
    STOP RUN.
IN-A.
    RELEASE SA-REC FROM FUNCTION UPPER-CASE(WA).
OUT-A.
    RETURN SA AT END DISPLAY "NONE" END-RETURN
    DISPLAY "RELEASED " SA-REC.
IN-N.
    RELEASE SN-REC FROM FUNCTION NATIONAL-OF(WA).
OUT-N.
    RETURN SN AT END DISPLAY "NONE" END-RETURN
    IF SN-REC = N"1abc" DISPLAY "RELEASED NATIONAL WHOLE" ELSE DISPLAY "RELEASED NATIONAL WRONG" END-IF.
