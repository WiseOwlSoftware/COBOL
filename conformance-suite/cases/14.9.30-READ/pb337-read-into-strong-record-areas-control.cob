*>--- conformance-case
*> id: pb337-read-into-strong-record-areas-control
*> rules: [SR-14.9.30.3-2, 2014-SR-14.9.29.2-2, 2002-SR-14.8.29.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb337-read-into-strong-record-areas:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N3-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb337n3.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 F-REC-1 PIC X(4).
01 F-REC-2 PIC X(4).
WORKING-STORAGE SECTION.
01 T1 IS TYPEDEF STRONG.
   05 T1-A PIC X(4).
01 WS-STRONG PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
           CLOSE SQF
           OPEN INPUT SQF
    READ SQF INTO WS-STRONG
        AT END CONTINUE
    END-READ
    CLOSE SQF
    DISPLAY "OK"
    STOP RUN.
