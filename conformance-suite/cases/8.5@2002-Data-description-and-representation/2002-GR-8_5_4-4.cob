      *>--- conformance-case
      *> id: 2002-GR-8_5_4-4
      *> rules: [2002-GR-8.5.4-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.4 GR4 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ZF ASSIGN TO "ZLTEST"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ZF
           RECORD IS VARYING IN SIZE TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  ZREC.
           05 ZCH PIC X OCCURS 0 TO 10 TIMES DEPENDING ON WS-N.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-N   PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT ZF
           MOVE 0 TO WS-N
           MOVE 0 TO WS-LEN
           WRITE ZREC
           MOVE 2 TO WS-N
           MOVE "AB" TO ZREC
           MOVE 2 TO WS-LEN
           WRITE ZREC
           CLOSE ZF
           OPEN INPUT ZF
           MOVE 99 TO WS-LEN
           READ ZF
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN1=" WS-LEN-E
           READ ZF
           MOVE WS-LEN TO WS-N
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN2=" WS-LEN-E " DATA=" ZREC
           CLOSE ZF
           STOP RUN.
