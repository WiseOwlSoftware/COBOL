      *>--- conformance-case
      *> id: SR-12_4_5_6_3-3
      *> rules: [SR-12.4.5.6.3-3, 2014-SR-12.4.4.5.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.5.2 SR3 at 2014.
      *> §2023:12.4.5.6.3 SR3 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKEYF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               ALTERNATE RECORD KEY IS IDX-ALT
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-ALT  PIC X(6).
           05 IDX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "0001" TO IDX-KEY
           MOVE "ZEBRA " TO IDX-ALT
           MOVE "FIRST" TO IDX-DATA
           WRITE IDX-REC
           MOVE "0002" TO IDX-KEY
           MOVE "APPLE " TO IDX-ALT
           MOVE "SECOND" TO IDX-DATA
           WRITE IDX-REC
           MOVE "0003" TO IDX-KEY
           MOVE "MANGO " TO IDX-ALT
           MOVE "THIRD" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "MANGO " TO IDX-ALT
           READ IDX-FILE KEY IS IDX-ALT
               INVALID KEY DISPLAY "NOTFOUND"
           END-READ
           DISPLAY IDX-KEY
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY IDX-KEY
           MOVE "A     " TO IDX-ALT
           START IDX-FILE KEY IS NOT LESS THAN IDX-ALT
               INVALID KEY DISPLAY "NOSTART"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY IDX-KEY
           CLOSE IDX-FILE
           STOP RUN.
