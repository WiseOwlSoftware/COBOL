*>--- conformance-case
*> id: scr-sr-crt-status-in-the-file-section-control
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-crt-status-in-the-file-section: the same program without the violation;
*> the item CRT-ST is described in the working-storage section, and
*> the record of the file F1 has the name F1-R.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC104.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SRC104.DAT".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-R PIC X(4).
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(4).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
