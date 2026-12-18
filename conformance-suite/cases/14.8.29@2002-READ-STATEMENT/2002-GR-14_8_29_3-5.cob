      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-5
      *> rules: [2002-GR-14.8.29.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR5 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "RDINTO.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RDINTO.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE RECORD CONTAINS 10 CHARACTERS.
       01  OUT-REC PIC X(10).
       FD  IN-FILE RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  WS-LONG  PIC X(15).
       01  WS-SHORT PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABCDEFGHIJ" TO OUT-REC
           WRITE OUT-REC
           MOVE "KLMNOPQRST" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           MOVE ALL "*" TO WS-LONG
           MOVE ALL "*" TO WS-SHORT
           OPEN INPUT IN-FILE
           READ IN-FILE INTO WS-LONG
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY "[" WS-LONG "]"
           READ IN-FILE INTO WS-SHORT
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "[" WS-SHORT "]"
           CLOSE IN-FILE
           STOP RUN.
