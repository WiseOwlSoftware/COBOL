      *>--- conformance-case
      *> id: 2014-GR-12_4_4_11_3-3
      *> rules: [2014-GR-12.4.4.11.3-3, 2014-GR-9.1.7.3-p4]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.3 GR3 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D33.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MK ASSIGN TO "d33.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS MK-K
               FILE STATUS IS ST.
           SELECT OFF-F ASSIGN TO "d33.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS OF-K
               FILE STATUS IS ST.
           SELECT SRC ASSIGN TO "d33s.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS SK SOURCE IS S1 S2
               FILE STATUS IS ST.
           SELECT SWP ASSIGN TO "d33s.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS WK SOURCE IS W2 W1
               FILE STATUS IS ST.
           SELECT SAME-F ASSIGN TO "d33.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS SM-K
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MK.
       01  MK-R.
           05 MK-K PIC X(4).
           05 MK-D PIC X(4).
       FD  OFF-F.
       01  OF-R.
           05 OF-D PIC X(4).
           05 OF-K PIC X(4).
       FD  SRC.
       01  S-R.
           05 S1 PIC X(2).
           05 S2 PIC X(2).
       FD  SWP.
       01  W-R.
           05 W1 PIC X(2).
           05 W2 PIC X(2).
       FD  SAME-F.
       01  SM-R.
           05 SM-K PIC X(4).
           05 SM-D PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT MK
           MOVE "K001DATA" TO MK-R  WRITE MK-R
           CLOSE MK
           OPEN INPUT OFF-F
           DISPLAY "OFFSET " ST
           OPEN INPUT SAME-F
           DISPLAY "SAME " ST
           CLOSE SAME-F
           OPEN OUTPUT SRC
           CLOSE SRC
           OPEN INPUT SWP
           DISPLAY "SOURCE-ORDER " ST
           STOP RUN.
