*>--- conformance-case
*> id: pb743-alternate-key-numeric-control
*> rules: [SR-12.4.5.6.3-2, 2014-SR-12.4.4.5.2-2, 2002-SR-12.3.4.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb743-alternate-key-numeric:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB743AKNUMK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb743aknumK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-ALT PIC X(3).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
