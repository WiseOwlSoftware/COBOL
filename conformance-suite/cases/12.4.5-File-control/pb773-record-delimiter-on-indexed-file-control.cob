*>--- conformance-case
*> id: pb773-record-delimiter-on-indexed-file-control
*> rules: [SR-12.4.5.2-11, 2014-FMT-12.4.4.1, 2014-SR-12.4.4.2-11,
*>    2002-SR-12.3.4.2-12]
*> accept: {from: 2002}
*> requires: [A.3-26]
*> source-format: free
*>---
*> The control of pb773-record-delimiter-on-indexed-file:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773IXRDK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb773ixrdK.dat"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS STANDARD-1.
DATA DIVISION.
FILE SECTION.
FD IXF RECORD IS VARYING IN SIZE FROM 5 TO 10.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
