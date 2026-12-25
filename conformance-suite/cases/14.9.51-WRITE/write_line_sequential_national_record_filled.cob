*>--- conformance-case
*> id: write_line_sequential_national_record_filled
*> rules: [GR-14.9.51.4-22]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.4.12, A.4.13]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR22: the record area of a line sequential file is filled
*> "to the right of the rightmost non-space character with one or more space
*> characters depending on the value of data-name-1", national spaces when the
*> record is national.
*> The first record is AB with a length of five national characters: three
*> national spaces are written, and the READ gives the length of five. The
*> second has a length of two and nothing is filled. A compiler that drops the
*> trailing spaces of the line gives the length of two for both; one that fills
*> with alphanumeric spaces shows no THREE NATIONAL SPACES.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRLSNAT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT V ASSIGN TO "wrlsnat.dat"
        ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS S.
    SELECT W ASSIGN TO "wrlsnat.dat"
        ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD V RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
    DEPENDING ON L.
01 VR PIC N(6).
FD W RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
    DEPENDING ON M.
01 WR PIC N(6).
WORKING-STORAGE SECTION.
01 N5 PIC N(5) VALUE N"AB".
01 N2 PIC N(2) VALUE N"AB".
01 L PIC 99.
01 M PIC 99.
01 S PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT V
    MOVE N"AB" TO VR
    COMPUTE L = FUNCTION BYTE-LENGTH (N5)
    WRITE VR
    DISPLAY "WRITE " S
    MOVE N"AB" TO VR
    COMPUTE L = FUNCTION BYTE-LENGTH (N2)
    WRITE VR
    DISPLAY "WRITE " S
    CLOSE V
    OPEN INPUT W
    MOVE 0 TO M
    READ W AT END DISPLAY "END" END-READ
    IF M = FUNCTION BYTE-LENGTH (N5) DISPLAY "FIVE CHARACTERS" END-IF
    IF WR (1:2) = N"AB" DISPLAY "AB" END-IF
    IF WR (3:3) = N"   " DISPLAY "THREE NATIONAL SPACES" END-IF
    MOVE 0 TO M
    READ W AT END DISPLAY "END" END-READ
    IF M = FUNCTION BYTE-LENGTH (N2) DISPLAY "TWO CHARACTERS" END-IF
    IF WR (1:2) = N"AB" DISPLAY "AB" END-IF
    CLOSE W
    STOP RUN.
