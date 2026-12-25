*>--- conformance-case
*> id: pb334-read-key-sequential-org-control
*> rules: [SR-14.9.30.3-10, 2014-SR-14.9.29.2-8, 2002-SR-14.8.29.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb334-read-key-sequential-org:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334NKY-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334nky.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC.
           05 SQ-K       PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-K          PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQF
           CLOSE SQF
           OPEN INPUT SQF
           MOVE "AAA" TO WS-K
           READ SQF
           END-READ
           CLOSE SQF
           DISPLAY "OK"
           STOP RUN.
