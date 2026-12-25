*>--- conformance-case
*> id: g2023-alternate-key-source-occurs-control
*> rules: [SR-12.4.5.6.3-1]
*> accept: {from: 2023}
*> requires: [A.3-40]
*> source-format: free
*>---
*> The control of g2023-alternate-key-source-occurs:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354ALOCBK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "P354ALOCBK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS PK SOURCE IS IX-DATA IX-AG.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(6).
   05 IX-AG.
      10 IX-ALT PIC X(4) OCCURS 2 TIMES.
   05 IX-DATA PIC X(6).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF CLOSE IXF
    STOP RUN.
