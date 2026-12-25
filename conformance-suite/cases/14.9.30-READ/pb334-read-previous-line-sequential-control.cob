*>--- conformance-case
*> id: pb334-read-previous-line-sequential-control
*> rules: [SR-14.9.30.3-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> pb334-read-previous-line-sequential:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334NLS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LSF ASSIGN TO "pb334nls.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  LSF.
       01  LS-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LSF
           CLOSE LSF
           OPEN INPUT LSF
           READ LSF RECORD
               AT END CONTINUE
           END-READ
           CLOSE LSF
           DISPLAY "OK"
           STOP RUN.
