      *>--- conformance-case
      *> id: indexed_key_positions_fixed
      *> rules: [GR-9.1.7.4-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: which fixed file attributes OPEN validates is the
      *> implementor's (§2023:14.9.27.4 GR10).
      *> ISO/IEC 1989:2023 §2023:9.1.7.4 p4 (GR-9.1.7.4-p4): "Both the
      *> prime record and any alternate record keys are made up from one
      *> or more portions of the record area associated with the file."
      *> The alternate keys written in another clause order must still
      *> open with 00 (ORDER). Every other connector changes one
      *> attribute of the prime or an alternate key, its position
      *> included, and must get 39.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KATTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS A-K
               ALTERNATE RECORD KEY IS A-1
               ALTERNATE RECORD KEY IS A-2 WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT B ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS B-K
               ALTERNATE RECORD KEY IS B-2 WITH DUPLICATES
               ALTERNATE RECORD KEY IS B-1
               FILE STATUS IS ST.
           SELECT C ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS C-K
               ALTERNATE RECORD KEY IS C-1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS C-2 WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT D ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS D-K
               ALTERNATE RECORD KEY IS D-1
               ALTERNATE RECORD KEY IS D-2 WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT E ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS E-K
               ALTERNATE RECORD KEY IS E-1
               ALTERNATE RECORD KEY IS E-2 WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT F ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K
               ALTERNATE RECORD KEY IS F-1
               ALTERNATE RECORD KEY IS F-2 WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT G ASSIGN TO "kattr.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS G-K
               ALTERNATE RECORD KEY IS G-1
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 A-REC.
          05 A-K PIC XX.
          05 A-1 PIC XX.
          05 A-2 PIC XX.
       FD B.
       01 B-REC.
          05 B-K PIC XX.
          05 B-1 PIC XX.
          05 B-2 PIC XX.
       FD C.
       01 C-REC.
          05 C-K PIC XX.
          05 C-1 PIC XX.
          05 C-2 PIC XX.
       FD D.
       01 D-REC.
          05 D-1 PIC XX.
          05 D-K PIC XX.
          05 D-2 PIC XX.
       FD E.
       01 E-REC.
          05 E-K PIC XX.
          05 E-2 PIC XX.
          05 E-1 PIC XX.
       FD F.
       01 F-REC.
          05 F-K PIC XX.
          05 F-1 PIC XX.
          05 F-2 PIC X. 05 FILLER PIC X.
       FD G.
       01 G-REC.
          05 G-K PIC XX.
          05 G-1 PIC XX.
          05 G-2 PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT A
           MOVE "112233" TO A-REC WRITE A-REC
           CLOSE A
           OPEN INPUT B
           DISPLAY "ORDER 00=" ST
           IF ST = "00" CLOSE B END-IF
           OPEN INPUT C
           DISPLAY "DUPS 39=" ST
           IF ST = "00" CLOSE C END-IF
           OPEN INPUT D
           DISPLAY "PRIMEPOS 39=" ST
           IF ST = "00" CLOSE D END-IF
           OPEN INPUT E
           DISPLAY "ALTPOS 39=" ST
           IF ST = "00" CLOSE E END-IF
           OPEN INPUT F
           DISPLAY "ALTLEN 39=" ST
           IF ST = "00" CLOSE F END-IF
           OPEN INPUT G
           DISPLAY "ALTCOUNT 39=" ST
           IF ST = "00" CLOSE G END-IF
           STOP RUN.
