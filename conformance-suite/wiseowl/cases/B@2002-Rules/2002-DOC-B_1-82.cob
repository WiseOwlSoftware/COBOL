      *>--- conformance-case
      *> id: 2002-DOC-B_1-82
      *> rules: [2002-DOC-B.1-82, 2014-DOC-A.1-97]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.2 with docs/conformance 2002-DOC-B.1-82: the
      *> implementation defines no I-O status 0x. Every successful
      *> statement, at the sites where an implementor could report
      *> more, answers a status the standard itself defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DNS106.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "l1dns106q.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSQ.
           SELECT RL ASSIGN TO "l1dns106r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FSR.
           SELECT IX ASSIGN TO "l1dns106i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K
               FILE STATUS IS FSI.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-R PIC X(4).
       FD RL.
       01 RL-R PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X(2).
          05 IX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FSQ PIC XX.
       01 FSR PIC XX.
       01 FSI PIC XX.
       01 RK  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> SEQUENTIAL
           OPEN OUTPUT SQ
           DISPLAY "SQ-OPEN-OUT-1=" FSQ
           MOVE "AAAA" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-1=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-1=" FSQ
           OPEN OUTPUT SQ
           DISPLAY "SQ-OPEN-OUT-2=" FSQ
           MOVE "BBBB" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-2=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-2=" FSQ
           OPEN EXTEND SQ
           DISPLAY "SQ-OPEN-EXTEND=" FSQ
           MOVE "CCCC" TO SQ-R
           WRITE SQ-R
           DISPLAY "SQ-WRITE-3=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-3=" FSQ
           OPEN I-O SQ
           DISPLAY "SQ-OPEN-IO=" FSQ
           MOVE "ZZ" TO FSQ
           UNLOCK SQ
           DISPLAY "SQ-UNLOCK=" FSQ
           READ SQ
           DISPLAY "SQ-READ-IO=" FSQ
           MOVE "DDDD" TO SQ-R
           REWRITE SQ-R
           DISPLAY "SQ-REWRITE=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-4=" FSQ
           OPEN INPUT SQ
           DISPLAY "SQ-OPEN-IN=" FSQ
           READ SQ
           DISPLAY "SQ-READ-1=" FSQ
           READ SQ
           DISPLAY "SQ-READ-2=" FSQ
           CLOSE SQ
           DISPLAY "SQ-CLOSE-5=" FSQ
      *> RELATIVE
           OPEN OUTPUT RL
           DISPLAY "RL-OPEN-OUT=" FSR
           MOVE 1 TO RK
           MOVE "R1R1" TO RL-R
           WRITE RL-R
           DISPLAY "RL-WRITE-1=" FSR
           MOVE 2 TO RK
           MOVE "R2R2" TO RL-R
           WRITE RL-R
           DISPLAY "RL-WRITE-2=" FSR
           CLOSE RL
           DISPLAY "RL-CLOSE-1=" FSR
           OPEN I-O RL
           DISPLAY "RL-OPEN-IO=" FSR
           MOVE "ZZ" TO FSR
           UNLOCK RL RECORDS
           DISPLAY "RL-UNLOCK=" FSR
           MOVE 1 TO RK
           READ RL
           DISPLAY "RL-READ-RANDOM=" FSR
           MOVE "R1X1" TO RL-R
           REWRITE RL-R
           DISPLAY "RL-REWRITE=" FSR
           MOVE 2 TO RK
           START RL KEY IS EQUAL TO RK
           DISPLAY "RL-START=" FSR
           READ RL NEXT
           DISPLAY "RL-READ-NEXT=" FSR
           DELETE RL
           DISPLAY "RL-DELETE=" FSR
           CLOSE RL
           DISPLAY "RL-CLOSE-2=" FSR
      *> INDEXED
           OPEN OUTPUT IX
           DISPLAY "IX-OPEN-OUT=" FSI
           MOVE "K1" TO IX-K
           MOVE "d1" TO IX-D
           WRITE IX-R
           DISPLAY "IX-WRITE-1=" FSI
           MOVE "K2" TO IX-K
           MOVE "d2" TO IX-D
           WRITE IX-R
           DISPLAY "IX-WRITE-2=" FSI
           CLOSE IX
           DISPLAY "IX-CLOSE-1=" FSI
           OPEN I-O IX
           DISPLAY "IX-OPEN-IO=" FSI
           MOVE "ZZ" TO FSI
           UNLOCK IX
           DISPLAY "IX-UNLOCK=" FSI
           MOVE "K1" TO IX-K
           READ IX
           DISPLAY "IX-READ-RANDOM=" FSI
           MOVE "x1" TO IX-D
           REWRITE IX-R
           DISPLAY "IX-REWRITE=" FSI
           MOVE "K2" TO IX-K
           START IX KEY IS EQUAL TO IX-K
           DISPLAY "IX-START=" FSI
           READ IX NEXT
           DISPLAY "IX-READ-NEXT=" FSI
           DELETE IX
           DISPLAY "IX-DELETE=" FSI
           CLOSE IX
           DISPLAY "IX-CLOSE-2=" FSI
           STOP RUN.
