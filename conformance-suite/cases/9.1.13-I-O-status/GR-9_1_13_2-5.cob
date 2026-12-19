      *>--- conformance-case
      *> id: GR-9_1_13_2-5
      *> rules: [GR-9.1.13.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.2 GR5 (I-O status). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSTAT06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "LSTAT06.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STAT1.
           SELECT IN-FILE ASSIGN TO "LSTAT06.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STAT2.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC        PIC X(10).
       FD  IN-FILE.
       01  IN-REC         PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT1       PIC XX.
       01  WS-STAT2       PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABCDEFGHIJ" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY "STATUS=" WS-STAT2
           DISPLAY "REC=" IN-REC
           CLOSE IN-FILE
           STOP RUN.
