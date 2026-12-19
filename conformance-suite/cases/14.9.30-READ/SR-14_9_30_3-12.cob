      *>--- conformance-case
      *> id: SR-14_9_30_3-12
      *> rules: [SR-14.9.30.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR12 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "RDQUALF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY OF IREC.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "0001" TO IKEY OF IREC
           MOVE "ALPHA" TO IDATA OF IREC
           WRITE IREC
               INVALID KEY DISPLAY "WRITE FAIL 1"
           END-WRITE
           MOVE "0002" TO IKEY OF IREC
           MOVE "BRAVO" TO IDATA OF IREC
           WRITE IREC
               INVALID KEY DISPLAY "WRITE FAIL 2"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "9999" TO IKEY OF WS-REC
           MOVE "0002" TO IKEY OF IREC
           READ IFILE KEY IS IKEY OF IREC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY IDATA OF IREC
           END-READ
           MOVE "0001" TO IKEY OF IREC
           READ IFILE KEY IS IKEY OF IREC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY IDATA OF IREC
           END-READ
           CLOSE IFILE
           STOP RUN.
