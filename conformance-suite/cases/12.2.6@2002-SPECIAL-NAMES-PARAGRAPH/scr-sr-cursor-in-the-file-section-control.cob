*>--- conformance-case
*> id: scr-sr-cursor-in-the-file-section-control
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-cursor-in-the-file-section: the same program without the violation;
*> the item CUR-POS is described in the working-storage section,
*> and the record of the file F1 has the name F1-R.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC103.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SRC103.DAT".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-R PIC 9(6).
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
