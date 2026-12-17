      *>--- conformance-case
      *> id: 2002-GR-13_16_31_3-3
      *> rules: [2002-GR-13.16.31.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR3 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLREDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "LVLOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  REC-A PIC X(6).
       01  REC-B.
           05  REC-B1 PIC X(3).
           05  REC-B2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABCDEF" TO REC-A
           DISPLAY REC-B2
           DISPLAY REC-B1
           WRITE REC-A
           CLOSE OUT-FILE
           STOP RUN.
