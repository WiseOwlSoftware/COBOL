      *>--- conformance-case
      *> id: 2014-GR-9_1_11-p1
      *> rules: [2014-GR-9.1.11-p1]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.11 p1 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "fpiidx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               ALTERNATE RECORD KEY IS XA WITH DUPLICATES
               LOCK MODE IS MANUAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR.
           05 XK PIC X.
           05 XA PIC X.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-S SECTION.
           USE AFTER ERROR PROCEDURE ON X.
       E-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT X
           MOVE "9a" TO XR
           WRITE XR
           MOVE "7b" TO XR
           WRITE XR
           MOVE "5c" TO XR
           WRITE XR
           MOVE "3d" TO XR
           WRITE XR
           MOVE "1e" TO XR
           WRITE XR
           CLOSE X
           OPEN I-O X
           MOVE "a" TO XA
           READ X KEY IS XA
           DISPLAY "READ " XR " " ST
           UNLOCK X
           DISPLAY "UNLOCK " ST
           READ X NEXT
           DISPLAY "NEXT " XR " " ST
           MOVE "2z" TO XR
           WRITE XR
           DISPLAY "WRITE " ST
           READ X NEXT
           DISPLAY "NEXT " XR " " ST
           MOVE "9y" TO XR
           WRITE XR
           DISPLAY "WRITE DUP " ST
           READ X NEXT
           DISPLAY "NEXT " XR " " ST
           MOVE "9x" TO XR
           REWRITE XR
           DISPLAY "REWRITE " ST
           READ X NEXT
           DISPLAY "NEXT " XR " " ST
           READ X NEXT
           DISPLAY "NEXT " XR " " ST
           CLOSE X
           STOP RUN.
