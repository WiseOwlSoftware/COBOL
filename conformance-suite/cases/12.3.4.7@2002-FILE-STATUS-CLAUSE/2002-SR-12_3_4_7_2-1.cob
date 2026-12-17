      *>--- conformance-case
      *> id: 2002-SR-12_3_4_7_2-1
      *> rules: [2002-SR-12.3.4.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.2 SR1 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FSQUAL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT OF GRP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  WS-STAT PIC XX VALUE "XX".
       01  GRP-B.
           05  WS-STAT PIC XX VALUE "YY".
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           DISPLAY WS-STAT OF GRP-A
           DISPLAY WS-STAT OF GRP-B
           CLOSE OUT-FILE
           STOP RUN.
