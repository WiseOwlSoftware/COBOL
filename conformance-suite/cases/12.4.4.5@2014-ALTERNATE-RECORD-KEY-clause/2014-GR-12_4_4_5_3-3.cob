      *>--- conformance-case
      *> id: 2014-GR-12_4_4_5_3-3
      *> rules: [2014-GR-12.4.4.5.3-3, 2014-GR-9.1.7.3-p4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.5.3 GR3 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3GR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-M ASSIGN TO "a3gr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               ALTERNATE RECORD KEY IS M-ALT
               FILE STATUS IS ST.
           SELECT IX-L ASSIGN TO "a3gr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-KEY
               ALTERNATE RECORD KEY IS L-ALT
               FILE STATUS IS ST.
           SELECT IX-P ASSIGN TO "a3gr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P-KEY
               ALTERNATE RECORD KEY IS P-ALT
               FILE STATUS IS ST.
           SELECT IX-S ASSIGN TO "a3gr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-KEY
               ALTERNATE RECORD KEY IS S-ALT
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IX-M.
       01 M-REC.
          05 M-KEY PIC X(4).
          05 M-ALT PIC X(2).
          05 M-D PIC X(4).
       FD IX-L.
       01 L-REC.
          05 L-KEY PIC X(4).
          05 L-ALT PIC X(3).
          05 L-D PIC X(3).
       FD IX-P.
       01 P-REC.
          05 P-KEY PIC X(4).
          05 P-D PIC X(2).
          05 P-ALT PIC X(2).
          05 P-E PIC X(2).
       FD IX-S.
       01 S-REC.
          05 S-KEY PIC X(4).
          05 S-ALT PIC X(2).
          05 S-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX-M
           MOVE "K001BBdata" TO M-REC
           WRITE M-REC
           CLOSE IX-M
           OPEN INPUT IX-S
           DISPLAY "SAME " ST
           CLOSE IX-S
           OPEN INPUT IX-L
           DISPLAY "LENGTH " ST
           OPEN INPUT IX-P
           DISPLAY "PLACE " ST
           STOP RUN.
