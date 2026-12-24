      *>--- conformance-case
      *> id: FMT-12_4_5_15_2
      *> rules: [FMT-12.4.5.15.2, 2014-FMT-12.4.4.1]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.15.2 (SHARING clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.4.5.15.3 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               SHARING NO
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SFILE
           DISPLAY WS-STAT
           MOVE "ABCDE" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SFILE
           READ SFILE
           DISPLAY SREC
           CLOSE SFILE
           STOP RUN.
