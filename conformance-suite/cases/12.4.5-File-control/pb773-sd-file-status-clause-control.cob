*>--- conformance-case
*> id: pb773-sd-file-status-clause-control
*> rules: [SR-12.4.5.2-11, 2014-SR-12.4.4.2-11, 2002-SR-12.3.4.2-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb773-sd-file-status-clause:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773SDFSK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb773sdfsK.tmp".
DATA DIVISION.
FILE SECTION.
SD SRT.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
WORKING-STORAGE SECTION.
01 WS-FS PIC XX.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
