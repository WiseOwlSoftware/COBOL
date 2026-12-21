      *>--- conformance-case
      *> id: SR-14_9_41_3-3
      *> rules: [SR-14.9.41.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR3 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.4.5.7.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STKEYIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE IS STD1
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC XX.
           05 IDX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "10" TO IDX-KEY
           MOVE "AAAA" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           MOVE "20" TO IDX-KEY
           MOVE "BBBB" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           MOVE "30" TO IDX-KEY
           MOVE "CCCC" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "15" TO IDX-KEY
           START IDX-FILE KEY IS GREATER THAN OR EQUAL TO IDX-KEY
               INVALID KEY DISPLAY "INVALID 1"
           END-START
           READ IDX-FILE NEXT RECORD AT END DISPLAY "EOF 1"
           END-READ
           DISPLAY IDX-KEY " " IDX-DATA
           MOVE "25" TO IDX-KEY
           START IDX-FILE KEY IS NOT LESS THAN IDX-KEY
               INVALID KEY DISPLAY "INVALID 2"
           END-START
           READ IDX-FILE NEXT RECORD AT END DISPLAY "EOF 2"
           END-READ
           DISPLAY IDX-KEY " " IDX-DATA
           MOVE "10" TO IDX-KEY
           START IDX-FILE KEY IS EQUAL TO IDX-KEY
               INVALID KEY DISPLAY "INVALID 3"
           END-START
           READ IDX-FILE NEXT RECORD AT END DISPLAY "EOF 3"
           END-READ
           DISPLAY IDX-KEY " " IDX-DATA
           CLOSE IDX-FILE
           STOP RUN.
