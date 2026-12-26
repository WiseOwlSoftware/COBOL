*>--- conformance-case
*> id: write_line_varying_without_depending_drops_spaces
*> rules: [GR-14.9.51.4-21]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.51.4 GR21: "For a line sequential file with a file description entry not containing a RECORD clause with the
*> DEPENDING phrase, any spaces to the right of the rightmost non-space character are not transferred".
*> The RECORD clause of F has the VARYING phrase and no DEPENDING phrase. The first record is AB and six spaces, so its line
*> has two characters. V, a second file connector of the file, has the DEPENDING phrase: after a READ, LEN is "the number of
*> bytes in the record just read" (§2023:13.18.43.4 GR15). The second record has its spaces inside and all eight characters.
*> Fails if any RECORD IS VARYING clause makes the WRITE statement transfer the spaces on the right: LEN is 8.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRVNODEP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrvnodep.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT V ASSIGN TO "wrvnodep.txt" ORGANIZATION IS LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS.
01 F-REC.
   05 F-A PIC X(4).
   05 F-B PIC X(4).
FD V RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS DEPENDING ON LEN.
01 V-REC PIC X(8).
WORKING-STORAGE SECTION.
01 LEN PIC 99.
01 LEN-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "AB" TO F-A
    MOVE SPACES TO F-B
    WRITE F-REC
    MOVE "CD" TO F-A
    MOVE "EFGH" TO F-B
    WRITE F-REC
    CLOSE F
    OPEN INPUT V
    READ V
    MOVE LEN TO LEN-E
    DISPLAY "SPACES ON THE RIGHT " LEN-E
    READ V
    MOVE LEN TO LEN-E
    DISPLAY "SPACES INSIDE " LEN-E
    CLOSE V
    STOP RUN.
