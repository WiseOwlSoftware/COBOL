      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-13
      *> rules: [2002-GR-14.8.47.3-13, 2014-GR-14.9.47.3-14]
      *> accept: [2002, 2014]
      *> requires: [A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR13: "If the execution of a WRITE statement
      *> is unsuccessful, the write operation does not take place,
      *> the content of the record area is unaffected, and the I-O
      *> status of the write file connector is set to a value
      *> indicating the cause of the condition". A WRITE with the
      *> prime key of a record in the file is unsuccessful, status
      *> 22: the record area keeps "K1NEW" and the file its "K1OLD".
      *> A WRITE to a file open in input mode is unsuccessful, status
      *> 48: control goes to the USE procedure, which shows the
      *> record area and ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS T-K
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC.
           05 T-K PIC X(2).
           05 T-D PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT " " TREC
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "K1OLD" TO TREC
           WRITE TREC INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE TFILE
           OPEN I-O TFILE
           MOVE "K1NEW" TO TREC
           WRITE TREC
               INVALID KEY DISPLAY "INVALID KEY " WS-STAT " " TREC
               NOT INVALID KEY DISPLAY "NOT INVALID KEY"
           END-WRITE
           MOVE "K1" TO T-K
           READ TFILE INVALID KEY DISPLAY "NO RECORD" END-READ
           DISPLAY "FILE HAS " TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           MOVE "K2ADD" TO TREC
           WRITE TREC
           DISPLAY "WRITE ACCEPTED"
           CLOSE TFILE
           STOP RUN.
