      *>--- conformance-case
      *> id: 2014-GR-9_1_7_3-p4-2
      *> rules: [2014-GR-9.1.7.3-p4]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.7.3 p4 (Organization). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCOMPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-F ASSIGN TO "ncompa.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS M-K
               ALTERNATE RECORD KEY IS MA SOURCE IS M-A M-B
               FILE STATUS IS ST.
           SELECT L-F ASSIGN TO "ncompa.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS L-K
               ALTERNATE RECORD KEY IS LA SOURCE IS L-AB
               FILE STATUS IS ST.
           SELECT S-F ASSIGN TO "ncompa.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS S-K
               ALTERNATE RECORD KEY IS SA SOURCE IS S-A S-B
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  M-F.
       01  M-R.
           05 M-K PIC X(2).
           05 M-A PIC X(2).
           05 M-B PIC X(2).
       FD  L-F.
       01  L-R.
           05 L-K PIC X(2).
           05 L-AB PIC X(4).
       FD  S-F.
       01  S-R.
           05 S-K PIC X(2).
           05 S-A PIC X(2).
           05 S-B PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT M-F
           MOVE "K1AABB" TO M-R
           WRITE M-R
           CLOSE M-F
           OPEN INPUT L-F
           DISPLAY "COUNT " ST
           OPEN INPUT S-F
           DISPLAY "SAME " ST
           CLOSE S-F
           STOP RUN.
