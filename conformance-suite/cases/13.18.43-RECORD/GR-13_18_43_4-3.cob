      *>--- conformance-case
      *> id: GR-13_18_43_4-3
      *> rules: [GR-13.18.43.4-3, 2014-GR-13.18.43.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR3 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.43.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The record has 6 bytes by its count (WS-CNT is 1) and 10 by
      *> WS-LEN: the READ gives 10. No element above the count is
      *> read, for its content is undefined (§2023:13.18.38.4 GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RECSIZE.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           RECORD IS VARYING IN SIZE FROM 6 CHARACTERS
               DEPENDING ON WS-LEN.
       01  RREC.
           05  RKEY        PIC X(4).
           05  RTAB        PIC X(2) OCCURS 1 TO 3 TIMES
                           DEPENDING ON WS-CNT.
       WORKING-STORAGE SECTION.
       01  WS-CNT          PIC 9 VALUE 3.
       01  WS-LEN          PIC 99 VALUE 0.
       01  WS-FS           PIC XX.
       01 WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 3 TO WS-CNT
           MOVE "ABCD" TO RKEY
           MOVE "11" TO RTAB (1)
           MOVE "22" TO RTAB (2)
           MOVE "33" TO RTAB (3)
           MOVE 1 TO WS-CNT
           MOVE 10 TO WS-LEN
           WRITE RREC
           DISPLAY "WRITE10 " WS-FS
           CLOSE RFILE
           MOVE 0 TO WS-LEN
           OPEN INPUT RFILE
           READ RFILE
               AT END DISPLAY "EOF"
           END-READ
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "READ " WS-FS " " WS-LEN-E
           DISPLAY RKEY
           DISPLAY RTAB (1)
           CLOSE RFILE
           STOP RUN.
