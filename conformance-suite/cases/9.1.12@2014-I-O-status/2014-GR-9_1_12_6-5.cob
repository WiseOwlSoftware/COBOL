      *>--- conformance-case
      *> id: 2014-GR-9_1_12_6-5
      *> rules: [2014-GR-9.1.12.6-5, 2014-GR-13.18.51.3-1,
      *>    2014-GR-13.18.51.3-4]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.3-21, 2014-A.4.7, 2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:9.1.12.6 GR5 (I-O status). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CS45.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-S1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FP ASSIGN TO "cs45.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FC ASSIGN TO "cs45.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS CS.
           SELECT FW ASSIGN TO "cs45w.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS.
       DATA DIVISION.
       FILE SECTION.
       FD FP CODE-SET IS A-S1.
       01 PR PIC X(4).
       FD FC CODE-SET IS A-S1.
       01 C-A SELECT WHEN C-IS-A.
           05 C-A-KEY PIC X.
              88 C-IS-A VALUE "A".
           05 C-A-TXT PIC X(3).
       01 C-B SELECT WHEN C-IS-B.
           05 C-B-KEY PIC X.
              88 C-IS-B VALUE "B".
           05 C-B-TXT PIC X(3).
       FD FW CODE-SET IS A-S1.
       01 W-A SELECT WHEN W-IS-A.
           05 W-A-KEY PIC X.
              88 W-IS-A VALUE "A".
           05 W-A-TXT PIC X(3).
       01 W-B SELECT WHEN W-IS-B.
           05 W-B-KEY PIC X.
              88 W-IS-B VALUE "B".
           05 W-B-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01 CS PIC XX.
       01 WS PIC XX.
       01 SRC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FP.
           MOVE "Aaaa" TO PR.
           WRITE PR.
           MOVE "Zzzz" TO PR.
           WRITE PR.
           CLOSE FP.
           OPEN INPUT FC.
           READ FC END-READ.
           DISPLAY "READ-A=" CS.
           READ FC END-READ.
           DISPLAY "READ-Z=" CS.
           CLOSE FC.
           OPEN OUTPUT FW.
           MOVE "Zzzz" TO SRC.
           WRITE FILE FW FROM SRC.
           DISPLAY "WF-Z=" WS.
           MOVE "Aaaa" TO SRC.
           WRITE FILE FW FROM SRC.
           DISPLAY "WF-A=" WS.
           CLOSE FW.
           STOP RUN.
