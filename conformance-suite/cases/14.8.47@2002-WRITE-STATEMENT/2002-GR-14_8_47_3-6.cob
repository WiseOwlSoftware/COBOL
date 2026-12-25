      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-6
      *> rules: [2002-GR-14.8.47.3-6, 2014-GR-14.9.47.3-7, 2002-GR-14.8.47.3-11, 2014-GR-14.9.47.3-12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR6 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRT06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRT06.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM WS-REC
           DISPLAY WS-REC
           MOVE "KLMNOPQRST" TO WS-REC
           WRITE OUT-REC FROM WS-REC
           DISPLAY WS-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
           DISPLAY OUT-REC
           READ OUT-FILE
           DISPLAY OUT-REC
           CLOSE OUT-FILE
           STOP RUN.
