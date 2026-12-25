*>--- conformance-case
*> id: pb694-read-no-into-sequential-ok
*> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb694-read-no-into-sequential:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB694N1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIN ASSIGN TO "PB694N1-C.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FIN RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       NOT-RUN.
           OPEN INPUT FIN.
           READ FIN INTO W AT END CONTINUE END-READ.
           READ FIN INTO W AT END CONTINUE END-READ.
           CLOSE FIN.
           STOP RUN.
