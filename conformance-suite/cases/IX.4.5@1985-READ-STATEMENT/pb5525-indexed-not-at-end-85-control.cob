      *>--- conformance-case
      *> id: pb5525-indexed-not-at-end-85-control
      *> rules: [1985-SR-IX.4.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5525-indexed-not-at-end-85: the READ has the
      *> NEXT phrase. The file has one record, so NOT AT END is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5525IDXNAEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "PB5525IN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IFILE.
       FILE-ERR-PARA.
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "ALPHA" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW1".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           READ IFILE NEXT RECORD
               NOT AT END DISPLAY IDATA.
           CLOSE IFILE.
           STOP RUN.
