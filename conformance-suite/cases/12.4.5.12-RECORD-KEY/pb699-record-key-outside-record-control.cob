*>--- conformance-case
*> id: pb699-record-key-outside-record-control
*> rules: [SR-12.4.5.12.3-2, 2002-SR-12.3.4.12.2-2,
*>    2014-SR-12.4.4.11.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb699-record-key-outside-record and of record-key-in-the-record-of-another-file:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699RKXK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699rkxK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
    SELECT OTHER-F ASSIGN TO "p699rkxO.dat".
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
FD OTHER-F.
01 O-REC PIC X(3).
WORKING-STORAGE SECTION.
01 WS-OUTSIDE PIC X(3).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
