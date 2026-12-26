*>--- conformance-case
*> id: use_file_matches_exception_name_differs
*> rules: [2002-GR-14.8.45.3-3, 2014-GR-14.9.45.3-3, GR-14.9.49.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR3 c) (§2014:14.9.45.3 GR3 c), §2002:14.8.45.3 GR3 c)): of the USE statements with a file-name
*> and a level-3 exception-name, "If the exception condition that was raised matches exception-name-2 and the exception
*> condition is associated with file-name-2, that declarative is executed."
*> The READ at the end of the empty file F raises EC-I-O-AT-END, I-O status 10, which is not fatal: control returns
*> after the READ. The first USE statement names F too, with EC-I-O-INVALID-KEY: it does not match, and the
*> second one, with EC-I-O-AT-END, is executed.
*> A compiler that compares only the file of a USE statement with the FILE phrase displays INVALID KEY.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. UFMEND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "ufmend.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-INVALID-KEY FILE F.
D1-P.
    DISPLAY "INVALID KEY " ST.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F.
D2-P.
    DISPLAY "AT END " ST.
END DECLARATIVES.
M SECTION.
M-P.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY "AFTER THE READ " ST
    CLOSE F
    STOP RUN.
