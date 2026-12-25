*>--- conformance-case
*> id: pb699-alternate-key-outside-record-control
*> rules: [SR-12.4.5.6.3-2, 2014-SR-12.4.4.5.2-2, 2002-SR-12.3.4.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb699-alternate-key-outside-record:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699AKXK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699akxK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-DATA.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
WORKING-STORAGE SECTION.
01 WS-OUTSIDE PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
