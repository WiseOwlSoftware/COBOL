      *>--- conformance-case
      *> id: 2002-GR-14_6_8_2-3
      *> rules: [2002-GR-14.6.8.2-3, 2014-SR-8.10-T1.24,
      *>    2002-SR-8.10-T1.18]
      *> accept: [2002, 2014]
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8.2 GR3 (RETRY phrase). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETRYFV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RETRYFV.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RFILE-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE "ABC" TO RFILE-REC
           WRITE RFILE-REC RETRY FOREVER
           DISPLAY "W " WS-FS
           CLOSE RFILE
           OPEN INPUT RFILE
           MOVE SPACES TO RFILE-REC
           READ RFILE RETRY FOREVER
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY "R " WS-FS
           DISPLAY RFILE-REC
           CLOSE RFILE
           STOP RUN.
