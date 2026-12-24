      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p1
      *> rules: [2002-GR-9.1.14-p1, 2014-GR-9.1.14-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRMODE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SHRDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SSTAT.
           SELECT TFILE ASSIGN TO "SHRDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS TSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(9).
       FD  TFILE.
       01  TREC PIC X(9).
       WORKING-STORAGE SECTION.
       01  SSTAT PIC XX.
       01  TSTAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SHARING WITH NO OTHER SFILE
           MOVE "SHARED-OK" TO SREC
           WRITE SREC
           OPEN INPUT TFILE
           IF TSTAT(1:1) = "0"
               DISPLAY "ALLOWED"
               CLOSE TFILE
           ELSE
               DISPLAY "DENIED"
           END-IF
           CLOSE SFILE
           STOP RUN.
