*>--- conformance-case
*> id: pb1073-alternate-key-at-another-alternate-position-control
*> rules: [SR-12.4.5.6.3-4, 2014-SR-12.4.4.5.2-4, 2002-SR-12.3.4.5.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1073-alternate-key-at-another-alternate-position:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1073ALTALTK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb1073altaltK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-GRP WITH DUPLICATES
        ALTERNATE RECORD KEY IS IX-G2 WITH DUPLICATES.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(4).
   05 IX-GRP.
      10 IX-G1 PIC X(2).
      10 IX-G2 PIC X(2).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
