      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1_3-p1
      *> rules: [2002-GR-8.4.5.1.3-p1, 2014-GR-8.4.5.1.3-p1,
      *>    2014-FMT-13.4.4.1, 2002-FMT-13.3.4.1, FMT-13.4.5.2,
      *>    GR-8.4.6.2.4-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1.3 p1 (Local and global names). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
