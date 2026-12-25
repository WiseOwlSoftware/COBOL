*>--- conformance-case
*> id: exception_file_after_a_later_success_on_another_file
*> rules: [2002-RV-15.23-p1, 2002-RV-15.24-p1, 2014-RV-15.25-p1,
*>    2014-RV-15.26-p1, RV-15.28.1-p1, RV-15.29.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.23, §2014:15.25 and §2023:15.28.1: EXCEPTION-FILE returns the I-O
*> status value and the file-name "of the file connector, if any, associated
*> with the last exception status"; EXCEPTION-FILE-N (§2002:15.24, §2014:15.26,
*> §2023:15.29.1) the same as national characters. The last exception status
*> indicates "the last level-3 exception condition that was raised in the run
*> unit" (§2002:14.5.12.1), so statements that succeed on another file later
*> leave the value as it was. READ of the empty file Read-F gives status 10;
*> OPEN and WRITE of Other-F then succeed.
*> At last Other-F has an exception too, the second READ at its end, and the
*> functions tell of Other-F, whose connector the last exception status has.
*> Fails if the functions tell of the file accessed last: 00Other-F, or if
*> they keep the file of the first exception: 10Read-F at the end.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXFLATER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Read-F ASSIGN TO "exflatr1.dat" FILE STATUS IS FR.
    SELECT Other-F ASSIGN TO "exflatr2.dat" FILE STATUS IS FO.
DATA DIVISION.
FILE SECTION.
FD Read-F.
01 R PIC X(5).
FD Other-F.
01 O PIC X(5).
WORKING-STORAGE SECTION.
01 FR PIC XX.
01 FO PIC XX.
01 X PIC X(12).
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON Read-F.
D-P.
    DISPLAY "READ-F  " FR.
D-O SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON Other-F.
D-Q.
    DISPLAY "OTHER-F " FO.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT Read-F
    CLOSE Read-F
    OPEN INPUT Read-F
    READ Read-F
    OPEN OUTPUT Other-F
    DISPLAY "OPEN    " FO
    PERFORM SHOW-IT
    WRITE O FROM "HELLO"
    DISPLAY "WRITE   " FO
    PERFORM SHOW-IT
    CLOSE Other-F
    OPEN INPUT Other-F
    READ Other-F
    READ Other-F
    PERFORM SHOW-IT
    CLOSE Other-F
    CLOSE Read-F
    STOP RUN.
SHOW-IT.
    DISPLAY "FILE   [" FUNCTION EXCEPTION-FILE "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N) TO X
    DISPLAY "FILE-N [" X "]".
