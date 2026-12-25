      *>--- conformance-case
      *> id: 2002-GR-9_1_12_4-2
      *> rules: [2002-GR-9.1.12.4-2, 2014-GR-9.1.12.4-2, GR-9.1.13.5-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.4 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> The later texts have the same rule: §2014:9.1.12.4 GR2 and
      *> §2023:9.1.13.5 GR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "DUPREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "UNEXPECTED INVALID"
               NOT INVALID KEY DISPLAY "WRITE1 OK"
           END-WRITE
           DISPLAY "STATUS1 " WS-STAT
           MOVE "SECOND" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "DUPLICATE KEY"
               NOT INVALID KEY DISPLAY "UNEXPECTED OK"
           END-WRITE
           DISPLAY "STATUS2 " WS-STAT
           CLOSE REL-FILE
           STOP RUN.
