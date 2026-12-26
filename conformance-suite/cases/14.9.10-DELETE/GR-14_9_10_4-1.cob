      *>--- conformance-case
      *> id: GR-14_9_10_4-1
      *> rules: [GR-14.9.10.4-1, 2014-GR-9.1.12.6-9,
      *>    2002-GR-9.1.12.6-9]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR1: "The open mode of the file connector
      *> referenced by file-name-1 shall be I-O". The DELETE of record
      *> 2 in that mode succeeds, and the record is gone. The DELETE of
      *> a file that has been closed gives status 49 (§2023:9.1.13.7
      *> item 9: "not open in the I-O mode"). The declarative ends in
      *> RESUME AT NEXT STATEMENT, so the program goes on past it.
      *> Fails if a file that is not open gets another status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELTSTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-KEY PIC X.
          05 F-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       IO-ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "1" TO F-KEY
           MOVE "ONE" TO F-DATA
           WRITE F-REC
           MOVE "2" TO F-KEY
           MOVE "TWO" TO F-DATA
           WRITE F-REC
           MOVE "3" TO F-KEY
           MOVE "THR" TO F-DATA
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           MOVE "2" TO F-KEY
           DELETE F RECORD
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "DELETED " WS-STAT
           END-DELETE
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY F-KEY " " F-DATA
               END-READ
           END-PERFORM
           CLOSE F
           MOVE "XX" TO WS-STAT
           DELETE F RECORD
           DISPLAY "CLOSED " WS-STAT
           STOP RUN.
