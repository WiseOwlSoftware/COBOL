      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-4
      *> rules: [2002-SR-14.8.37.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR4 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STQUAL.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY OF IDX-REC.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-DATA PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT IDX-FILE
           MOVE "001" TO IDX-KEY OF IDX-REC
           MOVE "ALPHA" TO IDX-DATA OF IDX-REC
           WRITE IDX-REC
           MOVE "002" TO IDX-KEY OF IDX-REC
           MOVE "BRAVO" TO IDX-DATA OF IDX-REC
           WRITE IDX-REC
           MOVE "003" TO IDX-KEY OF IDX-REC
           MOVE "GAMMA" TO IDX-DATA OF IDX-REC
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "002" TO IDX-KEY OF IDX-REC
           START IDX-FILE KEY IS NOT LESS THAN IDX-KEY OF IDX-REC
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-DATA OF IDX-REC
           READ IDX-FILE NEXT RECORD
           DISPLAY IDX-DATA OF IDX-REC
           CLOSE IDX-FILE
           STOP RUN.
