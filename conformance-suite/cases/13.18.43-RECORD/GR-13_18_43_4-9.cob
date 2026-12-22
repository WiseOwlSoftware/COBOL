      *>--- conformance-case
      *> id: GR-13_18_43_4-9
      *> rules: [GR-13.18.43.4-9, 2014-GR-13.18.43.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.43.4 GR9 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.43.4 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VFILEMIN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  SHORT-REC PIC X(5).
       01  LONG-REC  PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN  PIC 99.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDE" TO SHORT-REC
           MOVE 4 TO WS-LEN
           WRITE SHORT-REC
           DISPLAY "WRITE4 " WS-STAT
           MOVE 5 TO WS-LEN
           WRITE SHORT-REC
           DISPLAY "WRITE5 " WS-STAT
           CLOSE VFILE
           OPEN INPUT VFILE
           MOVE 0 TO WS-LEN
           READ VFILE
           DISPLAY "READ " WS-STAT " " WS-LEN
           DISPLAY SHORT-REC
           CLOSE VFILE
           STOP RUN.
