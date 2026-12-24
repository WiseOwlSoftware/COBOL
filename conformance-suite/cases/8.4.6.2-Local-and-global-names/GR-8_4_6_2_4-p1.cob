      *>--- conformance-case
      *> id: GR-8_4_6_2_4-p1
      *> rules: [GR-8.4.6.2.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.4: a contained program reads by the record-key-name of
      *> a GLOBAL file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               ALTERNATE RECORD KEY IS SKEY SOURCE IS IPART1 IPART2
                   WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE GLOBAL.
       01  IREC.
           05 IKEY   PIC X(4).
           05 IPART1 PIC X(2).
           05 IPART2 PIC X(2).
           05 IDATA  PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           MOVE "0001AAXXFIRST" TO IREC
           WRITE IREC
           MOVE "0002BBYYSECND" TO IREC
           WRITE IREC
           MOVE "0003CCZZTHIRD" TO IREC
           WRITE IREC
           CLOSE IFILE
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           OPEN INPUT IFILE
           MOVE "BB" TO IPART1
           MOVE "YY" TO IPART2
           READ IFILE KEY IS SKEY
               INVALID KEY DISPLAY "BAD"
               NOT INVALID KEY DISPLAY IDATA
           END-READ
           CLOSE IFILE
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
