      *>--- conformance-case
      *> id: GR-12_4_5_6_4-5
      *> rules: [GR-12.4.5.6.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.6.4 GR5 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ALTKEYF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R1-KEY
               ALTERNATE RECORD KEY IS R1-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R1.
           05 R1-KEY  PIC X(4).
           05 R1-ALT  PIC X(4).
           05 R1-DATA PIC X(6).
       01  R2.
           05 R2-K    PIC X(4).
           05 R2-A    PIC X(4).
           05 R2-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "0001" TO R2-K
           MOVE "ZZZZ" TO R2-A
           MOVE "ALPHA1" TO R2-DATA
           WRITE R2
               INVALID KEY DISPLAY "WRITE1 FAILED"
           END-WRITE
           MOVE "0002" TO R2-K
           MOVE "AAAA" TO R2-A
           MOVE "BRAVO2" TO R2-DATA
           WRITE R2
               INVALID KEY DISPLAY "WRITE2 FAILED"
           END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE "AAAA" TO R1-ALT
           READ F KEY IS R1-ALT
               INVALID KEY DISPLAY "READ1 FAILED"
               NOT INVALID KEY DISPLAY R2-DATA
           END-READ
           MOVE "0001" TO R1-KEY
           READ F KEY IS R1-KEY
               INVALID KEY DISPLAY "READ2 FAILED"
               NOT INVALID KEY DISPLAY R2-DATA
           END-READ
           CLOSE F
           STOP RUN.
