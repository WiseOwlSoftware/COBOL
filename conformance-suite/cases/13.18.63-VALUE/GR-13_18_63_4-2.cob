      *>--- conformance-case
      *> id: GR-13_18_63_4-2
      *> rules: [GR-13.18.63.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR2 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSVALINIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FSVALOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC.
           05  OUT-TXT    PIC X(5)  VALUE "HELLO".
           05  OUT-NUM    PIC 99    VALUE 42.
       WORKING-STORAGE SECTION.
       01  OUT-NUM-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           INITIALIZE OUT-REC
           DISPLAY "[" OUT-TXT "]"
           MOVE OUT-NUM TO OUT-NUM-E
           DISPLAY OUT-NUM-E
           INITIALIZE OUT-REC ALL TO VALUE
           DISPLAY "[" OUT-TXT "]"
           MOVE OUT-NUM TO OUT-NUM-E
           DISPLAY OUT-NUM-E
           CLOSE OUT-FILE
           STOP RUN.
