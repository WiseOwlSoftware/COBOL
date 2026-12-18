      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-2
      *> rules: [2002-GR-13.16.41.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR2 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSZDT2"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD CONTAINS 8 CHARACTERS.
       01  F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABCDEFGH" TO F-REC
           WRITE F-REC
           CLOSE F
           MOVE SPACES TO F-REC
           OPEN INPUT F
           READ F
           MOVE FUNCTION LENGTH(F-REC) TO WS-LEN
           DISPLAY F-REC
           DISPLAY WS-LEN
           CLOSE F
           STOP RUN.
