      *>--- conformance-case
      *> id: SR-12_4_5_6_3-6
      *> rules: [SR-12.4.5.6.3-6, 2014-SR-12.4.4.5.2-6, FMT-12.4.5.6.2]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR6 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:12.4.5.7.4 GR4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRUIT-FILE ASSIGN TO "ALTKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FR-ID
               ALTERNATE RECORD KEY IS NAME-KEY SOURCE IS FR-NAME
               COLLATING SEQUENCE IS STD1
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FRUIT-FILE.
       01  FR-REC.
           05  FR-ID    PIC X(3).
           05  FR-NAME  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS        PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT FRUIT-FILE
           MOVE "001" TO FR-ID
           MOVE "CHERRY" TO FR-NAME
           WRITE FR-REC
           MOVE "002" TO FR-ID
           MOVE "BANANA" TO FR-NAME
           WRITE FR-REC
           MOVE "003" TO FR-ID
           MOVE "APPLE" TO FR-NAME
           WRITE FR-REC
           CLOSE FRUIT-FILE
           OPEN INPUT FRUIT-FILE
           MOVE "BANANA" TO FR-NAME
           READ FRUIT-FILE KEY IS NAME-KEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY FR-ID
           END-READ
           MOVE "B" TO FR-NAME
           START FRUIT-FILE KEY IS NOT LESS THAN NAME-KEY
               INVALID KEY DISPLAY "START FAILED"
           END-START
           READ FRUIT-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY FR-NAME FR-ID
           END-READ
           CLOSE FRUIT-FILE
           STOP RUN.
