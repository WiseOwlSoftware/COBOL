      *>--- conformance-case
      *> id: FMT-14_9_47_2
      *> rules: [FMT-14.9.47.2]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.47.2 (UNLOCK statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UFILE ASSIGN TO "UNLKF"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  UFILE.
       01  UREC            PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT UFILE
           MOVE "ALPHA" TO UREC
           WRITE UREC
           CLOSE UFILE
           OPEN I-O UFILE
           READ UFILE
           UNLOCK UFILE RECORD
           DISPLAY UREC
           UNLOCK UFILE RECORDS
           UNLOCK UFILE
           CLOSE UFILE
           DISPLAY "DONE"
           STOP RUN.
