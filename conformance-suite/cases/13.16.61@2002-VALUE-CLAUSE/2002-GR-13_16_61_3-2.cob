      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-2
      *> rules: [2002-GR-13.16.61.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR2 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSVALINI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FSVALOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC.
           05 F-ALPHA PIC X(3) VALUE "ABC".
           05 F-NUM   PIC 99   VALUE 42.
       WORKING-STORAGE SECTION.
       01  F-NUM-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           INITIALIZE OUT-REC ALL TO VALUE
           DISPLAY F-ALPHA
           MOVE F-NUM TO F-NUM-E
           DISPLAY F-NUM-E
           CLOSE OUT-FILE
           STOP RUN.
