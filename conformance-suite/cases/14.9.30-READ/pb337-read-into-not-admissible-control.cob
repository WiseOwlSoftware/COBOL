*>--- conformance-case
*> id: pb337-read-into-not-admissible-control
*> rules: [SR-14.9.30.3-1, 2014-SR-14.9.29.2-1, 2002-SR-14.8.29.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb337-read-into-not-admissible:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N1-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb337n1.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 REC-A.
   05 A-1 PIC X(4).
01 REC-B.
   05 B-1 PIC 9(4) COMP.
WORKING-STORAGE SECTION.
01 WS-NUM PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
           CLOSE SQF
           OPEN INPUT SQF
    READ SQF INTO WS-NUM
        AT END CONTINUE
    END-READ
    CLOSE SQF
    DISPLAY "OK"
    STOP RUN.
