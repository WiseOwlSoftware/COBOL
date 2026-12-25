*>--- conformance-case
*> id: pb743-record-key-numeric-control
*> rules: [SR-12.4.5.12.3-2, 2014-SR-12.4.4.11.2-2,
*>    2002-SR-12.3.4.12.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb743-record-key-numeric:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB743RKNUMK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb743rknumK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
