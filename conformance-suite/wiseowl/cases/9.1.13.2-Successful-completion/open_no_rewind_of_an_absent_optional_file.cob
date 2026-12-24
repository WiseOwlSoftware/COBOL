*>--- conformance-case
*> id: open_no_rewind_of_an_absent_optional_file
*> rules: [GR-9.1.13.2-6, DOC-A.1-104]
*> accept: {from: 2002}
*> requires: [A.3-30, A.3-33]
*> source-format: free
*> portable: unverified
*>---
*> An OPEN INPUT with NO REWIND of an optional file that is not present: '05' (§2023:9.1.13.2 GR4a) and '07' (§2023:14.9.27.4
*> GR11) both apply, and "If more than one value applies, the implementor determines which of the applicable values to place
*> in the I-O status" (§2023:9.1.13.1). WiseOwl COBOL places '07' (docs/conformance/3/D-IO-STATUS-07-OR-05.md); this test
*> pins the choice. The first READ tells that the file is absent: '10' (§2023:9.1.13.4 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. NOREWOPT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL G ASSIGN TO "norewopt.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD G.
01 G-REC PIC X(8).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN INPUT G WITH NO REWIND
    DISPLAY "OPEN " ST
    READ G AT END CONTINUE END-READ
    DISPLAY "READ " ST
    CLOSE G
    STOP RUN.
