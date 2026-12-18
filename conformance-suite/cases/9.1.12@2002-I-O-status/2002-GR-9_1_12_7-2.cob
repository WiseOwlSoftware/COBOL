      *>--- conformance-case
      *> id: 2002-GR-9_1_12_7-2
      *> rules: [2002-GR-9.1.12.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.7 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since the implementor specifies when a deadlock is detected,
      *> what conforming program and conditions, if any, must make an
      *> input-output statement return I-O status 52 rather than 00?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT52.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DL-FILE ASSIGN TO "DLTEST52"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DL-FILE.
       01  DL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
           88 DEADLOCKED VALUE "52".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DL-FILE
           DISPLAY "OPEN " WS-STAT
           IF DEADLOCKED
               DISPLAY "OPEN DEADLOCK"
           ELSE
               DISPLAY "OPEN NO DEADLOCK"
           END-IF
           MOVE "ABCDEFGHIJ" TO DL-REC
           WRITE DL-REC
           DISPLAY "WRITE " WS-STAT
           IF DEADLOCKED
               DISPLAY "WRITE DEADLOCK"
           ELSE
               DISPLAY "WRITE NO DEADLOCK"
           END-IF
           CLOSE DL-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
