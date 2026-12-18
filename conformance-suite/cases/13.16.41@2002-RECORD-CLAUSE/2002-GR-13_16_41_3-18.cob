      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-18
      *> rules: [2002-GR-13.16.41.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR18 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECFMT3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD CONTAINS 5 TO 20 CHARACTERS.
       01  SHORT-REC        PIC X(5).
       01  LONG-REC         PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN           PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABCDE" TO SHORT-REC
           WRITE SHORT-REC
           MOVE "FGHIJKLMNOPQRSTUVWXY" TO LONG-REC
           WRITE LONG-REC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY SHORT-REC
           MOVE FUNCTION LENGTH(SHORT-REC) TO WS-LEN
           DISPLAY WS-LEN
           READ TFILE
           DISPLAY LONG-REC
           MOVE FUNCTION LENGTH(LONG-REC) TO WS-LEN
           DISPLAY WS-LEN
           CLOSE TFILE
           STOP RUN.
