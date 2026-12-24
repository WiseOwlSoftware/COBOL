      *>--- conformance-case
      *> id: 2002-GR-9_1_7_3-p2
      *> rules: [2002-GR-9.1.7.3-p2, 2014-GR-9.1.7.3-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-15, 2002-B.3-16, 2002-B.3-19, 2014-A.3-25, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.3 p2 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Records are inserted, changed or deleted 'based solely upon the
      *> value of its prime record key' and the key 'shall be unique'.
      *> START NOT LESS THAN SPACES and READ NEXT order depend on the
      *> collating sequence; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IDXPDAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "003" TO IKEY
           MOVE "CCCCC" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD 003" END-WRITE
           MOVE "001" TO IKEY
           MOVE "AAAAA" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD 001" END-WRITE
           MOVE "002" TO IKEY
           MOVE "BBBBB" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD 002" END-WRITE
           MOVE "002" TO IKEY
           MOVE "ZZZZZ" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "DUP 002"
               NOT INVALID KEY DISPLAY "NODUP 002"
           END-WRITE
           CLOSE IFILE
           OPEN I-O IFILE
           MOVE "002" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "MISSING 002"
               NOT INVALID KEY DISPLAY IREC
           END-READ
           MOVE "XXXXX" TO IDATA
           REWRITE IREC INVALID KEY DISPLAY "BAD REWRITE"
           END-REWRITE
           MOVE "001" TO IKEY
           DELETE IFILE INVALID KEY DISPLAY "BAD DELETE"
           END-DELETE
           MOVE "001" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "GONE 001"
               NOT INVALID KEY DISPLAY "STILL 001"
           END-READ
           MOVE "002" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "MISSING 002"
               NOT INVALID KEY DISPLAY IREC
           END-READ
           MOVE "003" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "MISSING 003"
               NOT INVALID KEY DISPLAY IREC
           END-READ
           CLOSE IFILE
           STOP RUN.
