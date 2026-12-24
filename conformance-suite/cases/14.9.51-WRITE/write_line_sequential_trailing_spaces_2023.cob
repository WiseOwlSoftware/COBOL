*>--- conformance-case
*> id: write_line_sequential_trailing_spaces_2023
*> rules: [GR-14.9.51.4-21]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.51.4 GR21: "For a line sequential file with a file description entry not containing a RECORD clause with the
*> DEPENDING phrase, any spaces to the right of the rightmost non-space character are not transferred to file-name-1."
*> A writes "AB" and six spaces, and a record with a space within it. V reads the same file with a RECORD clause that has the
*> DEPENDING phrase, so L is the size of the record read: 2, and 5 with the inner space.
*> For the national record "a space is defined to be the national space character": NA writes two characters and six spaces to
*> one file, NB the two characters alone from a record of two to another, and the sizes read back are the same, whatever the
*> size of a national character is in the file.
*> Fails if a space on the right is written, or if one within the text is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRLSTRAIL23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "wrlstra.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT V ASSIGN TO "wrlstra.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT NA ASSIGN TO "wrlstrn.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT NB ASSIGN TO "wrlstrm.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT VN ASSIGN TO "wrlstrn.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT VM ASSIGN TO "wrlstrm.txt" ORGANIZATION IS LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD A.
01 A-REC PIC X(8).
FD V RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS DEPENDING ON L.
01 V-REC PIC X(8).
FD NA.
01 NA-REC PIC N(8).
FD NB.
01 NB-REC PIC N(2).
FD VN RECORD IS VARYING IN SIZE FROM 1 TO 64 CHARACTERS DEPENDING ON LN.
01 VN-REC PIC X(64).
FD VM RECORD IS VARYING IN SIZE FROM 1 TO 64 CHARACTERS DEPENDING ON LM.
01 VM-REC PIC X(64).
WORKING-STORAGE SECTION.
01 L PIC 99.
01 LN PIC 99.
01 LM PIC 99.
01 L-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT A
    MOVE "AB" TO A-REC WRITE A-REC
    MOVE "CD EF" TO A-REC WRITE A-REC
    CLOSE A
    OPEN INPUT V
    READ V
    MOVE L TO L-E
    DISPLAY "SIZE" L-E " [" V-REC(1:L) "]"
    READ V
    MOVE L TO L-E
    DISPLAY "SIZE" L-E " [" V-REC(1:L) "]"
    CLOSE V
    OPEN OUTPUT NA
    MOVE N"AB" TO NA-REC WRITE NA-REC
    CLOSE NA
    OPEN OUTPUT NB
    MOVE N"AB" TO NB-REC WRITE NB-REC
    CLOSE NB
    OPEN INPUT VN
    READ VN
    CLOSE VN
    OPEN INPUT VM
    READ VM
    CLOSE VM
    IF LN = LM DISPLAY "NATIONAL SAME SIZE" ELSE DISPLAY "NATIONAL SPACES WRITTEN" END-IF
    STOP RUN.
