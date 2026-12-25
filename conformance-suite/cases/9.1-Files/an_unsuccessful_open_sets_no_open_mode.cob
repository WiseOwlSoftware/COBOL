*>--- conformance-case
*> id: an_unsuccessful_open_sets_no_open_mode
*> rules: [GR-9.1.4-p2, 2014-GR-9.1.4-p2, 2002-GR-9.1.4-p2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:9.1.4: "A file connector is placed in an open mode by the execution of a successful OPEN statement that
*> references the associated file-name."
*> No file has the name of FI when the first OPEN INPUT is executed. FI has no OPTIONAL phrase, so the OPEN is
*> unsuccessful with the status 35 (§2023:9.1.13.6 item 5). FI is then in no open mode: a CLOSE sets 42
*> (§2023:9.1.13.7 item 2), and once FO has created the file, an OPEN INPUT of FI is successful, where 41 would mean
*> that FI is already open (item 1).
*> Fails if a compiler sets the open mode before it finds the physical file.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSOPEN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FI ASSIGN TO "UNSOPEN.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-I.
    SELECT FO ASSIGN TO "UNSOPEN.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FI.
01 I-REC PIC X(4).
FD FO.
01 O-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST-I PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FI.
USE-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN INPUT FI
    DISPLAY "OPEN WITHOUT THE FILE " ST-I
    CLOSE FI
    DISPLAY "CLOSE " ST-I
    OPEN OUTPUT FO
    MOVE "DATA" TO O-REC
    WRITE O-REC
    CLOSE FO
    MOVE "??" TO ST-I
    OPEN INPUT FI
    DISPLAY "OPEN WITH THE FILE " ST-I
    READ FI AT END MOVE "NONE" TO I-REC END-READ
    DISPLAY "READ " I-REC
    CLOSE FI
    STOP RUN.
END PROGRAM UNSOPEN.
