      *>--- conformance-case
      *> id: write_rewrite_past_record_defined_bytes
      *> rules: [GR-14.9.35.4-15, GR-14.9.51.4-13, 2014-GR-14.9.33.3-15,
      *>    2014-GR-14.9.47.3-13]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> WRITE and REWRITE of a record longer than record-name-1: the
      *> content of the bytes past its end is undefined
      *> (§2023:14.9.51.4 GR13, §2023:14.9.35.4 GR15, §2002:14.8.47.3
      *> GR12, §2002:14.8.33.3 GR15), and the rest is not: the record
      *> has its own size and record-name-1's bytes stand at its start.
      *> The test shows only that.
      *>   R1 R2   relative, records of 20: ABCDE by WRITE, 01234 by
      *>           WRITE FROM; then klmno by REWRITE and 01234 by
      *>           REWRITE FROM.
      *>   X1      indexed, records of 20: KEY and ab.
      *>   V1      RECORD VARYING 5 TO 20 DEPENDING ON VF-LEN = 12: the
      *>           DEPENDING item gives the size of the record written
      *>           (§2002:13.16.41.3 GR13a), whatever the size of the
      *>           description named, so READ sets VF-LEN to 12, and the
      *>           REWRITE of 12 replaces a record of 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRPASTDB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "wrpdb-rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RL-KEY FILE STATUS IS RL-ST.
           SELECT XF ASSIGN TO "wrpdb-idx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XF-K FILE STATUS IS XF-ST.
           SELECT VF ASSIGN TO "wrpdb-var.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS VF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RL RECORD CONTAINS 20 CHARACTERS.
       01  RL-SHORT          PIC X(5).
       01  RL-LONG           PIC X(20).
       FD  XF RECORD CONTAINS 20 CHARACTERS.
       01  XF-SHORT.
           05 XF-SK          PIC X(3).
           05 XF-SJ          PIC X(2).
       01  XF-LONG.
           05 XF-K           PIC X(3).
           05 XF-REST        PIC X(17).
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON VF-LEN.
       01  VF-SHORT          PIC X(5).
       01  VF-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  RL-ST             PIC XX.
       01  XF-ST             PIC XX.
       01  VF-ST             PIC XX.
       01  RL-KEY            PIC 9(4).
       01  VF-LEN            PIC 99.
       01  WS-SRC            PIC X(20) VALUE "0123456789ABCDEFGHIJ".
       01  VF-LEN-E PIC Z9.
       PROCEDURE DIVISION.
      *> Relative file: WRITE, WRITE FROM, REWRITE, REWRITE FROM.
       PB4305-LEAD.
           OPEN OUTPUT RL
           MOVE ALL "Z" TO RL-LONG
           MOVE "ABCDE" TO RL-SHORT
           MOVE 1 TO RL-KEY
           WRITE RL-SHORT INVALID KEY CONTINUE END-WRITE
           DISPLAY "R1 WRITE=" RL-ST
           MOVE ALL "Y" TO RL-LONG
           MOVE 2 TO RL-KEY
           WRITE RL-SHORT FROM WS-SRC INVALID KEY CONTINUE END-WRITE
           DISPLAY "R2 WRITE=" RL-ST
           CLOSE RL
           OPEN I-O RL
           MOVE 1 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           MOVE ALL "X" TO RL-LONG
           MOVE "klmno" TO RL-SHORT
           REWRITE RL-SHORT INVALID KEY CONTINUE END-REWRITE
           DISPLAY "R1 REWRITE=" RL-ST
           MOVE ALL "W" TO RL-LONG
           MOVE 2 TO RL-KEY
           REWRITE RL-SHORT FROM WS-SRC INVALID KEY CONTINUE END-REWRITE
           DISPLAY "R2 REWRITE=" RL-ST
           CLOSE RL
           OPEN INPUT RL
           MOVE 1 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY "R1 READ=" RL-ST " [" RL-LONG (1:5) "]"
           MOVE 2 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY "R2 READ=" RL-ST " [" RL-LONG (1:5) "]"
           CLOSE RL
      *> Indexed file: WRITE and REWRITE with a key shorter than the record.
           OPEN OUTPUT XF
           MOVE ALL "Z" TO XF-LONG
           MOVE "KEY" TO XF-K
           MOVE "ab" TO XF-SJ
           WRITE XF-SHORT INVALID KEY CONTINUE END-WRITE
           DISPLAY "X1 WRITE=" XF-ST
           CLOSE XF
           OPEN I-O XF
           MOVE "KEY" TO XF-K
           READ XF INVALID KEY CONTINUE END-READ
           DISPLAY "X1 READ=" XF-ST " [" XF-LONG (1:5) "]"
           MOVE ALL "W" TO XF-REST
           MOVE "KEY" TO XF-K
           REWRITE XF-SHORT INVALID KEY CONTINUE END-REWRITE
           DISPLAY "X1 REWRITE=" XF-ST
           CLOSE XF
           OPEN INPUT XF
           MOVE "KEY" TO XF-K
           READ XF INVALID KEY CONTINUE END-READ
           DISPLAY "X1 READ2=" XF-ST " [" XF-LONG (1:5) "]"
           CLOSE XF
      *> Record sequential, DEPENDING ON: WRITE, then REWRITE of the record.
           OPEN OUTPUT VF
           MOVE ALL "Z" TO VF-LONG
           MOVE "ABCDE" TO VF-SHORT
           MOVE 12 TO VF-LEN
           WRITE VF-SHORT
           CLOSE VF
           OPEN I-O VF
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:5) "]"
           MOVE ALL "Q" TO VF-LONG
           MOVE "vwxyz" TO VF-SHORT
           MOVE 12 TO VF-LEN
           REWRITE VF-SHORT
           DISPLAY "V1 REWRITE=" VF-ST
           CLOSE VF
           OPEN INPUT VF
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ2=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:5) "]"
           CLOSE VF
           STOP RUN.
