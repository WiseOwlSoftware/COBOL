*>--- conformance-case
*> id: pb742-indexed-format-on-sort-merge-entry-control
*> rules: [SR-12.4.5.2-8, 2014-FMT-12.4.4.1, 2014-SR-12.4.4.2-8,
*>    2002-SR-12.3.4.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb742-indexed-format-on-sort-merge-entry:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SDIXK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb742sdixK.tmp" ORGANIZATION IS INDEXED
        RECORD KEY IS SR-KEY.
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
