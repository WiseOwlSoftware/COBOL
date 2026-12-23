      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_20-p1
      *> rules: [2002-GR-8.3.1.1.1.20-p1, 2014-GR-8.3.1.1.1.20-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.20 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           DISPLAY "START"
           CALL "INNERPGM" USING WS-X
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-X PIC X(5).
       PROCEDURE DIVISION USING LS-X.
           MOVE "HELLO" TO LS-X
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
