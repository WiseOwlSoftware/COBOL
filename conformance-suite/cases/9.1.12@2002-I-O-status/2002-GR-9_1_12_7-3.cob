      *>--- conformance-case
      *> id: 2002-GR-9_1_12_7-3
      *> rules: [2002-GR-9.1.12.7-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.7 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What maximum number of record locks per run unit does the
      *> implementation allow? Is it at least one, so a READ on a file
      *> with LOCK MODE AUTOMATIC must succeed rather than give 53?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST53.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "IOST53.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
           88  LOCK-LIMIT VALUE "53".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           DISPLAY "OPEN-OUT " WS-STAT
           MOVE "ABCDEFGHIJ" TO TREC
           WRITE TREC
           DISPLAY "WRITE " WS-STAT
           CLOSE TFILE
           DISPLAY "CLOSE " WS-STAT
           OPEN INPUT TFILE
           DISPLAY "OPEN-IN " WS-STAT
           READ TFILE
           DISPLAY "READ " WS-STAT
           IF LOCK-LIMIT
               DISPLAY "LOCK LIMIT"
           ELSE
               DISPLAY "NO LOCK LIMIT"
           END-IF
           DISPLAY TREC
           CLOSE TFILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
