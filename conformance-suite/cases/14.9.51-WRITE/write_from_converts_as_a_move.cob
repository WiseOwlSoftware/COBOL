*>--- conformance-case
*> id: write_from_converts_as_a_move
*> rules: [2002-GR-14.8.47.3-3, 2014-GR-14.9.47.3-3, GR-14.9.51.4-5, FMT-14.9.51.2,
*>    2002-SR-14.8.47.2-7, 2014-SR-14.9.47.2-7, SR-14.9.51.3-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.51.4 GR5 (§2014:14.9.47.3 GR3, §2002:14.8.47.3 GR3): a WRITE statement with record-name-1 and the
*> FROM phrase is equivalent to "MOVE identifier-1 TO record-name-1" or "MOVE literal-1 TO record-name-1",
*> "according to the rules specified for the MOVE statement", and then the same WRITE statement without the FROM
*> phrase.
*> The record is numeric-edited, so the MOVE statement aligns, truncates and edits: 1.5 becomes 1.50 with two
*> spaces before it, and 12.345 becomes 12.34 with one.
*> A compiler that copies the characters of the sending operand writes 15 and 12.345.
IDENTIFICATION DIVISION.
PROGRAM-ID. WFCAM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wfcam.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC ZZ9.99.
01 RX PIC X(6).
WORKING-STORAGE SECTION.
01 A PIC 9V9 VALUE 1.5.
PROCEDURE DIVISION.
P1.
    OPEN OUTPUT F
    WRITE R FROM A
    WRITE R FROM 12.345
    CLOSE F
    OPEN INPUT F
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "[" RX "]"
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "[" RX "]"
    CLOSE F
    STOP RUN.
