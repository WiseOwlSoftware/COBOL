      *>--- conformance-case
      *> id: 2014-GR-12_4_4_5_3-5
      *> rules: [2014-GR-12.4.4.5.3-5]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.5.3 GR5 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A5G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a5g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK SOURCE IS C B
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 RA.
          05 K PIC X(2).
          05 B PIC X(2).
          05 C PIC X(2).
       01 RB PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "01ZZ22" TO RB
           WRITE RB
           MOVE "02AA11" TO RB
           WRITE RB
           CLOSE F
           OPEN INPUT F
           MOVE "22" TO C
           MOVE "ZZ" TO B
           READ F KEY IS AK
           DISPLAY "R=" FS " " RB
           MOVE "00" TO C B
           START F KEY IS > AK
           READ F NEXT
           DISPLAY "N1=" RB
           READ F NEXT
           DISPLAY "N2=" RB
           CLOSE F
           STOP RUN.
