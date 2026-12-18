      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-2
      *> rules: [2002-SR-14.8.37.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR2 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "STSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE
           MOVE "AAAA" TO SREC
           WRITE SREC
           MOVE "BBBB" TO SREC
           WRITE SREC
           MOVE "CCCC" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SFILE
           READ SFILE
           READ SFILE
           READ SFILE
           START SFILE FIRST
           DISPLAY WS-STAT
           READ SFILE
           DISPLAY SREC
           READ SFILE
           DISPLAY SREC
           CLOSE SFILE
           STOP RUN.
