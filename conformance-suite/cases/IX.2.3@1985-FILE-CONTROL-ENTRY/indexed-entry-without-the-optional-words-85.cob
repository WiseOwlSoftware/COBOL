      *>--- conformance-case
      *> id: indexed-entry-without-the-optional-words-85
      *> rules: [1985-FMT-IX.2.3.2]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.2: the words TO, IS, MODE, KEY, WITH, AREA, AREAS
      *> and FILE are not underlined in the format of the file control
      *> entry of an indexed file, so each may be left out, and so may
      *> ORGANIZATION. The entry of IXA has none of them, the entry of
      *> IXB has them all; both files are written and read by the prime
      *> key and by an alternate key with duplicates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXNOOPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXA ASSIGN "IXNOOPTA"
               RESERVE 2
               INDEXED
               ACCESS DYNAMIC
               RECORD A-KEY
               ALTERNATE RECORD A-ALT DUPLICATES
               STATUS A-ST.
           SELECT IXB ASSIGN TO "IXNOOPTB"
               RESERVE 2 AREAS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               ALTERNATE RECORD KEY IS B-ALT WITH DUPLICATES
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXA.
       01  A-REC.
           05  A-KEY PIC X(2).
           05  A-ALT PIC X(2).
       FD  IXB.
       01  B-REC.
           05  B-KEY PIC X(2).
           05  B-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01  A-ST PIC XX VALUE SPACES.
       01  B-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXA IXB.
           MOVE "K2XX" TO A-REC B-REC.
           PERFORM WRITE-BOTH.
           MOVE "K1XX" TO A-REC B-REC.
           PERFORM WRITE-BOTH.
           CLOSE IXA IXB.
           OPEN INPUT IXA IXB.
           MOVE "K2" TO A-KEY B-KEY.
           READ IXA INVALID KEY DISPLAY "BAD READ".
           READ IXB INVALID KEY DISPLAY "BAD READ".
           DISPLAY "PRIME " A-REC " " A-ST " " B-REC " " B-ST.
           MOVE "XX" TO A-ALT B-ALT.
           READ IXA KEY A-ALT INVALID KEY DISPLAY "BAD READ".
           READ IXB KEY IS B-ALT INVALID KEY DISPLAY "BAD READ".
           DISPLAY "ALTERNATE " A-REC " " B-REC.
           READ IXA NEXT AT END DISPLAY "EARLY END".
           READ IXB NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "DUPLICATE " A-REC " " B-REC.
           CLOSE IXA IXB.
           STOP RUN.
       WRITE-BOTH.
           WRITE A-REC INVALID KEY DISPLAY "BAD WRITE".
           WRITE B-REC INVALID KEY DISPLAY "BAD WRITE".
