      *>--- conformance-case
      *> id: 2002-GR-13_16_30_3-1
      *> rules: [2002-GR-13.16.30.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.30.3 GR1 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(8) VALUE "ABCDEFGH".
       01 DST PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           MOVE SRC TO DST
           DISPLAY DST
           MOVE "12345678" TO DST
           DISPLAY DST
           STOP RUN.
