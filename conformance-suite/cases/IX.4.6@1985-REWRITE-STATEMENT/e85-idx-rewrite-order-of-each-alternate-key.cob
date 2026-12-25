      *>--- conformance-case
      *> id: e85-idx-rewrite-order-of-each-alternate-key
      *> rules: [1985-GR-IX.4.6.4-15, 1985-GR-IX.4.7.4-10]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR15a: "When the value of a specific alternate
      *> record key is not changed, the order of retrieval when that key
      *> is the key of reference remains unchanged." When it is changed
      *> and duplicates are permitted, the record is the last one of its
      *> set of duplicate records.
      *> Written: 01/AA/PP, 02/BB/PP, 03/BB/PP (key/A1/A2), so BASE is
      *> 01 02 03 by either alternate key.
      *>   B  REWRITE of 01 with A1 AA -> BB: 01 is last in the BB set,
      *>      A1 02 03 01. A2 is not changed: 01 02 03. A random READ by
      *>      A1 = BB gives the first of the set, 02.
      *>   C  REWRITE of 02 that changes neither key: both orders stay.
      *>   D  the same after CLOSE and OPEN INPUT.
      *> A compiler that moves the record last in the duplicates of every
      *> alternate key when one changes shows B A2 02 03 01; one that
      *> orders duplicates by the prime key shows B A1 01 02 03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85AKO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "e85ako.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-A2 WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 R-KEY PIC X(2).
           05 R-A1  PIC X(2).
           05 R-A2  PIC X(2).
           05 R-D   PIC X(1).
       WORKING-STORAGE SECTION.
       01  W-TAG  PIC X(4).
       01  W-LINE.
           05 W-K1 PIC X(3).
           05 W-K2 PIC X(3).
           05 W-K3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "01AAPPx" TO R.
           WRITE R INVALID KEY DISPLAY "W-INV" END-WRITE.
           MOVE "02BBPPx" TO R.
           WRITE R INVALID KEY DISPLAY "W-INV" END-WRITE.
           MOVE "03BBPPx" TO R.
           WRITE R INVALID KEY DISPLAY "W-INV" END-WRITE.
           CLOSE F.
           OPEN I-O F.
           MOVE "BASE" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "B-READ-INV"
           END-READ.
           MOVE "BB" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "B-RW-INV" END-REWRITE.
           MOVE "B" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2. PERFORM RANDOM-A1.
           MOVE "02" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "C-READ-INV"
           END-READ.
           MOVE "y" TO R-D.
           REWRITE R INVALID KEY DISPLAY "C-RW-INV" END-REWRITE.
           MOVE "C" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2. PERFORM RANDOM-A1.
           CLOSE F.
           OPEN INPUT F.
           MOVE "D" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2.
           CLOSE F.
           STOP RUN.
       WALK-A1.
           MOVE "AA" TO R-A1.
           START F KEY IS NOT LESS THAN R-A1
               INVALID KEY DISPLAY "A1-START-INV"
           END-START.
           PERFORM READ-THREE.
           DISPLAY W-TAG " A1 " W-LINE.
       WALK-A2.
           MOVE "PP" TO R-A2.
           START F KEY IS NOT LESS THAN R-A2
               INVALID KEY DISPLAY "A2-START-INV"
           END-START.
           PERFORM READ-THREE.
           DISPLAY W-TAG " A2 " W-LINE.
       READ-THREE.
           MOVE SPACES TO W-LINE.
           READ F NEXT AT END MOVE "EOF" TO W-K1 END-READ.
           IF W-K1 = SPACES MOVE R-KEY TO W-K1 END-IF.
           READ F NEXT AT END MOVE "EOF" TO W-K2 END-READ.
           IF W-K2 = SPACES MOVE R-KEY TO W-K2 END-IF.
           READ F NEXT AT END MOVE "EOF" TO W-K3 END-READ.
           IF W-K3 = SPACES MOVE R-KEY TO W-K3 END-IF.
       RANDOM-A1.
           MOVE "BB" TO R-A1.
           READ F KEY IS R-A1 INVALID KEY DISPLAY "R-INV" END-READ.
           DISPLAY W-TAG " R  " R-KEY.
