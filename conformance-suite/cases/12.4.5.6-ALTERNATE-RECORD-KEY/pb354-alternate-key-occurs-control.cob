*>--- conformance-case
*> id: pb354-alternate-key-occurs-control
*> rules: [SR-12.4.5.6.3-1, SR-12.4.5.12.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb354-alternate-key-occurs:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354ALOCK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p354alocK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(6).
   05 IX-AG.
      10 IX-ALT PIC X(4).
   05 IX-DATA PIC X(6).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF CLOSE IXF
    STOP RUN.
