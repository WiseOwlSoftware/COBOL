*>--- conformance-case
*> id: pb331-read-ignoring-with-lock-control
*> rules: [SR-14.9.30.3-3, 2014-SR-14.9.29.2-3, 2002-SR-14.8.29.2-4]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> The control of
*> pb331-read-ignoring-with-lock:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331SR3-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb331sr3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF. CLOSE SQF. OPEN INPUT SQF.
           READ SQF NEXT RECORD WITH LOCK
               AT END CONTINUE
           END-READ.
           CLOSE SQF.
           DISPLAY "OK"
           STOP RUN.
