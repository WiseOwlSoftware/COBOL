      *>--- conformance-case
      *> id: pb7032_relative_access_modes_85
      *> rules: [1985-GR-VIII.2.3.1-p1, 1985-FMT-VIII.2.3.2, 1985-SR-VIII.2.3.3-2,
      *>     1985-SR-VIII.2.4.3-3, 1985-GR-VIII.2.4.4-3, 1985-GR-VIII.2.4.4-4,
      *>     1985-GR-VIII.2.4.4-5, 1985-GR-VIII.2.5.3-1, 1985-GR-VIII.2.5.3-2,
      *>     1985-SR-VIII.3.2.3-1, 1985-SR-VIII.3.2.3-3,
      *>    2014-FMT-12.4.4.1, 2014-FMT-12.4.4.7.1,
      *>    2014-FMT-12.4.4.12.1, 1985-GR-VIII.1.1-p1,
      *>     1985-GR-VIII.2.3.4-5, 1985-FMT-VIII.2.4.2,
      *>    1985-FMT-VII.2.5.2, 1985-SR-VIII.2.4.3-4]
      *> accept: [85, 2014]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.4.4 GR3, GR4, GR5 and §1985:VIII.2.5.3 GR1, GR2.
      *> Three relative files, one for each access mode, each created by
      *> OUTPUT and read back after CLOSE. Sequential access numbers the
      *> records 1, 2, 3 and moves each number to the relative key item
      *> (§1985:VIII.4.9.4 GR11a). Dynamic access reads one record by
      *> the key item, then goes on sequentially in ascending record
      *> number order (§1985:VIII.2.4.4 GR2, GR4, §1985:VIII.4.5.4 GR4d,
      *> GR14, GR15); the records 5, 2 and 9 were written in that order
      *> and come back 2, 5, 9, and the key item holds the number of the
      *> record just read. Random access writes the record the key item
      *> names and refuses a second record of the same number with the
      *> invalid key condition (§1985:VIII.4.9.4 GR14a), I-O status 22
      *> (§1985:VIII.1.3.4 GR3). A record absent from the file is the
      *> invalid key condition, status 23 (§1985:VIII.1.3.4 GR3).
      *> Each leg fails if the access mode, the numbering or the key
      *> item is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "PB7032R1A"
               RESERVE 2 AREAS
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE IS WS-SKEY
               FILE STATUS IS WS-STAT-S.
           SELECT DYN-FILE ASSIGN TO "PB7032R1B"
               RESERVE 3 AREA
               RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE WS-DKEY
               FILE STATUS IS WS-STAT-D.
           SELECT RND-FILE ASSIGN TO "PB7032R1C"
               RESERVE 1
               ORGANIZATION RELATIVE
               ACCESS MODE RANDOM RELATIVE KEY WS-RKEY
               STATUS IS WS-STAT-R.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC          PIC X(6).
       FD  DYN-FILE.
       01  DYN-REC          PIC X(6).
       FD  RND-FILE.
       01  RND-REC          PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT-S        PIC XX.
       01  WS-STAT-D        PIC XX.
       01  WS-STAT-R        PIC XX VALUE "00".
       01  WS-SKEY          PIC 9(3) VALUE 0.
       01  WS-DKEY          PIC 9(3).
       01  WS-RKEY          PIC 9(3).
       01  WS-SHOW          PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "AAAAAA" TO SEQ-REC.
           WRITE SEQ-REC INVALID KEY DISPLAY "SEQ W1 INVALID".
           MOVE WS-SKEY TO WS-SHOW.
           DISPLAY "SEQ KEY" WS-SHOW.
           MOVE "BBBBBB" TO SEQ-REC.
           WRITE SEQ-REC INVALID KEY DISPLAY "SEQ W2 INVALID".
           MOVE WS-SKEY TO WS-SHOW.
           DISPLAY "SEQ KEY" WS-SHOW.
           MOVE "CCCCCC" TO SEQ-REC.
           WRITE SEQ-REC INVALID KEY DISPLAY "SEQ W3 INVALID".
           MOVE WS-SKEY TO WS-SHOW.
           DISPLAY "SEQ KEY" WS-SHOW.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "SEQ EARLY END".
           MOVE WS-SKEY TO WS-SHOW.
           DISPLAY "SEQ READ" WS-SHOW " " SEQ-REC.
           READ SEQ-FILE AT END DISPLAY "SEQ EARLY END".
           READ SEQ-FILE AT END DISPLAY "SEQ EARLY END".
           MOVE WS-SKEY TO WS-SHOW.
           DISPLAY "SEQ READ" WS-SHOW " " SEQ-REC.
           READ SEQ-FILE AT END DISPLAY "SEQ END " WS-STAT-S.
           CLOSE SEQ-FILE.
           OPEN OUTPUT DYN-FILE.
           MOVE 5 TO WS-DKEY.
           MOVE "FIVE55" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "DYN W5 INVALID".
           MOVE 2 TO WS-DKEY.
           MOVE "TWO222" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "DYN W2 INVALID".
           MOVE 9 TO WS-DKEY.
           MOVE "NINE99" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "DYN W9 INVALID".
           CLOSE DYN-FILE.
           OPEN I-O DYN-FILE.
           MOVE 3 TO WS-DKEY.
           READ DYN-FILE
               INVALID KEY DISPLAY "DYN R3 INVALID " WS-STAT-D
               NOT INVALID KEY DISPLAY "DYN R3 FOUND"
           END-READ.
           MOVE 2 TO WS-DKEY.
           READ DYN-FILE
               INVALID KEY DISPLAY "DYN R2 INVALID"
               NOT INVALID KEY DISPLAY "DYN R2 " DYN-REC
           END-READ.
           READ DYN-FILE NEXT RECORD
               AT END DISPLAY "DYN END"
               NOT AT END
                   MOVE WS-DKEY TO WS-SHOW
                   DISPLAY "DYN NEXT" WS-SHOW " " DYN-REC
           END-READ.
           READ DYN-FILE NEXT RECORD
               AT END DISPLAY "DYN END"
               NOT AT END
                   MOVE WS-DKEY TO WS-SHOW
                   DISPLAY "DYN NEXT" WS-SHOW " " DYN-REC
           END-READ.
           READ DYN-FILE NEXT RECORD
               AT END DISPLAY "DYN END " WS-STAT-D
               NOT AT END DISPLAY "DYN NEXT " DYN-REC
           END-READ.
           CLOSE DYN-FILE.
           OPEN OUTPUT RND-FILE.
           MOVE 7 TO WS-RKEY.
           MOVE "SEVEN7" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "RND W7 INVALID".
           MOVE "AGAIN7" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "RND W7 AGAIN " WS-STAT-R.
           CLOSE RND-FILE.
           OPEN INPUT RND-FILE.
           MOVE 7 TO WS-RKEY.
           READ RND-FILE
               INVALID KEY DISPLAY "RND R7 INVALID"
               NOT INVALID KEY DISPLAY "RND R7 " RND-REC
           END-READ.
           MOVE 8 TO WS-RKEY.
           READ RND-FILE
               INVALID KEY DISPLAY "RND R8 INVALID " WS-STAT-R
               NOT INVALID KEY DISPLAY "RND R8 " RND-REC
           END-READ.
           CLOSE RND-FILE.
           STOP RUN.
