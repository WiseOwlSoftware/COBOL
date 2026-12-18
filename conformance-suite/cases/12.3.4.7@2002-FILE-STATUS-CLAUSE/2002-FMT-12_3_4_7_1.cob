      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_7_1
      *> rules: [2002-FMT-12.3.4.7.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.1 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CLOSE F
           DISPLAY "STATUS CLAUSE ACCEPTED"
           STOP RUN.
