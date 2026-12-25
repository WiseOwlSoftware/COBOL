*>--- conformance-case
*> id: write_from_follows_the_rules_of_move
*> rules: [GR-14.9.51.4-5, 2014-GR-14.9.47.3-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:14.9.51.4 GR5 (§2014:14.9.47.3 GR3): WRITE with FROM is equivalent to
*> a MOVE of the identifier or literal to the record, according to the rules of
*> the MOVE statement, and then the WRITE without FROM.
*> The record holds Z in every position before each WRITE. The MOVE fills the
*> record with spaces after AB and after K, cuts CDEFGHIJ to 6 characters, and
*> edits 7.25 to the picture ZZ9.9. A compiler that copies the bytes of the
*> sender leaves the Z after AB and K, and writes 00725 for the number.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRFRMV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrfrmv1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "wrfrmv2.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(6).
FD G.
01 G-REC PIC ZZ9.9.
WORKING-STORAGE SECTION.
01 SHORT-X PIC X(2) VALUE "AB".
01 LONG-X PIC X(8) VALUE "CDEFGHIJ".
01 NUM PIC 9(3)V99 VALUE 7.25.
PROCEDURE DIVISION.
M-1.
    OPEN OUTPUT F
    MOVE ALL "Z" TO F-REC
    WRITE F-REC FROM SHORT-X
    MOVE ALL "Z" TO F-REC
    WRITE F-REC FROM LONG-X
    MOVE ALL "Z" TO F-REC
    WRITE F-REC FROM "K"
    CLOSE F
    OPEN OUTPUT G
    WRITE G-REC FROM NUM
    CLOSE G
    OPEN INPUT F
    READ F AT END DISPLAY "END" END-READ
    DISPLAY "[" F-REC "]"
    READ F AT END DISPLAY "END" END-READ
    DISPLAY "[" F-REC "]"
    READ F AT END DISPLAY "END" END-READ
    DISPLAY "[" F-REC "]"
    CLOSE F
    OPEN INPUT G
    READ G AT END DISPLAY "END" END-READ
    DISPLAY "[" G-REC "]"
    CLOSE G
    STOP RUN.
