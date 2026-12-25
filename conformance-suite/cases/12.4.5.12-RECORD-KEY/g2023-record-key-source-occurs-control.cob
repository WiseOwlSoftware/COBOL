*>--- conformance-case
*> id: g2023-record-key-source-occurs-control
*> rules: [SR-12.4.5.12.3-1]
*> accept: {from: 2023}
*> requires: [A.3-40]
*> source-format: free
*>---
*> The control of g2023-record-key-source-occurs:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354KYOCBK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "P354KYOCBK.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS PK SOURCE IS IX-DATA IX-KG.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KG.
      10 IX-KEY PIC X(3) OCCURS 2 TIMES.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF CLOSE IXF
    STOP RUN.
