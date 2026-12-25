*>--- conformance-case
*> id: pb773-sd-record-delimiter-clause-control
*> rules: [SR-12.4.5.2-11, 2014-SR-12.4.4.2-11, 2002-SR-12.3.4.2-12]
*> accept: {from: 2002}
*> requires: [A.3-26]
*> source-format: free
*>---
*> The control of pb773-sd-record-delimiter-clause:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773SDRDK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb773sdrdK.tmp"
        RECORD DELIMITER IS STANDARD-1.
DATA DIVISION.
FILE SECTION.
FD SRT RECORD IS VARYING IN SIZE FROM 5 TO 10.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
