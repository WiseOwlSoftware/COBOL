*>--- conformance-case
*> id: close_not_open_42
*> rules: [GR-9.1.13.7-2, GR-14.9.6.4-1, 2014-GR-9.1.12.6-2,
*>    2014-GR-14.9.6.3-1, 2002-GR-9.1.12.6-2, 2002-GR-14.8.6.3-1,
*>    GR-9.1.13.1-p1, 2002-GR-14.8.26.3-4, 2014-GR-14.9.26.3-4,
*>    GR-14.9.27.4-6, 2002-GR-14.8.6.3-4]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12.6 GR2: "I-O status = 42. A CLOSE or UNLOCK statement is attempted for a file connector that is not in an
*> open mode." §2014:14.9.6.3 GR1: "If the file connector is not open, the CLOSE statement is unsuccessful and the I-O
*> status indicator for the file connector is set to '42'."
*> A status that begins with 4 is fatal, and what follows the USE procedure is the implementor's (§2014:9.1.12), so the USE
*> procedure shows the status and leaves by RESUME AT NEXT STATEMENT (§2014:14.9.31.3 GR2).
*> Three CLOSE statements name a connector that is not open: one never opened, one never opened while another file is open,
*> and one closed before. The CLOSE of the open file is 00 and runs no USE procedure. A compiler that treats the CLOSE of a
*> closed file as done prints no USE line for it.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLOSE42.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "close42a.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS1.
    SELECT F2 ASSIGN TO "close42b.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS FS2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
FD F2.
01 R2 PIC X(4).
WORKING-STORAGE SECTION.
01 FS1 PIC XX VALUE "--".
01 FS2 PIC XX VALUE "--".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
D1-P.
    DISPLAY "USE F1 " FS1
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
D2-P.
    DISPLAY "USE F2 " FS2
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    DISPLAY "NEVER OPENED"
    CLOSE F1
    OPEN OUTPUT F1
    DISPLAY "OPEN " FS1
    MOVE "AAAA" TO R1
    WRITE R1
    DISPLAY "OTHER FILE"
    CLOSE F2
    MOVE "--" TO FS1
    CLOSE F1
    DISPLAY "CLOSE " FS1
    DISPLAY "CLOSED BEFORE"
    CLOSE F1
    DISPLAY "END"
    STOP RUN.
