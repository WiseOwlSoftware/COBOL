*>--- conformance-case
*> id: pb9204_exception_file_after_a_successful_statement
*> rules: [RV-15.28.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-EXCEPTION-FILE-ARGUMENT
*> (docs/conformance/3): EXCEPTION-FILE(file) gives the I-O status value the
*> file connector has now, so 10 after the at end condition and 00 after the
*> successful CLOSE that follows. EXCEPTION-FILE without an argument reports
*> the last exception status, which a successful statement does not change.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9204C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "pb9204c.txt" FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD FA.
01 RA PIC X(5).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
MAIN-1.
    OPEN OUTPUT FA
    CLOSE FA
    OPEN INPUT FA
    READ FA AT END CONTINUE END-READ
    DISPLAY "1 " FUNCTION EXCEPTION-FILE(FA) " " FUNCTION EXCEPTION-FILE
    CLOSE FA
    DISPLAY "2 " FUNCTION EXCEPTION-FILE(FA) " " FUNCTION EXCEPTION-FILE
    STOP RUN.
