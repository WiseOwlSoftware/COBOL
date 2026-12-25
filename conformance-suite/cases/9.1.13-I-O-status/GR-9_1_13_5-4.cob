      *>--- conformance-case
      *> id: GR-9_1_13_5-4
      *> rules: [GR-9.1.13.5-4, 2014-GR-9.1.12.4-4, 2002-GR-9.1.12.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.1.13.5 GR4 (I-O status). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELST24.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELST24.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC              PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY               PIC 9.
       01  WS-STAT              PIC XX.
       01  WS-BAD               PIC 99 VALUE 0.
       01  WS-KEY-E PIC X.
       01  WS-BAD-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           PERFORM 9 TIMES
               MOVE "RECORD" TO REL-REC
               WRITE REL-REC
                   INVALID KEY ADD 1 TO WS-BAD
               END-WRITE
           END-PERFORM
           DISPLAY "STATUS " WS-STAT
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "KEY " WS-KEY-E
           MOVE WS-BAD TO WS-BAD-E
           DISPLAY "BAD " WS-BAD-E
           MOVE "RECORD10" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "INVALID KEY"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE
           DISPLAY "STATUS " WS-STAT
           CLOSE REL-FILE
           STOP RUN.
