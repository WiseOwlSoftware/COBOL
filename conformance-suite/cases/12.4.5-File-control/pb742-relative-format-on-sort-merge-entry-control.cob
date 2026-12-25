*>--- conformance-case
*> id: pb742-relative-format-on-sort-merge-entry-control
*> rules: [SR-12.4.5.2-9, 2014-SR-12.4.4.2-9, 2002-SR-12.3.4.2-10, 2002-SR-12.3.4.2-11, 2014-SR-12.4.4.2-10, SR-12.4.5.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb742-relative-format-on-sort-merge-entry:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SDRELK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb742sdrelK.tmp"
        ORGANIZATION IS RELATIVE.
DATA DIVISION.
FILE SECTION.
FD SRT.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
