      *>--- conformance-case
      *> id: GR-13_18_27_4-3
      *> rules: [GR-13.18.27.4-3, SR-10.4-p4, GR-13.16.1-p1,
      *>    SR-8.4.6.2.1-p2, GR-8.4.6.2.2-p1, 2014-GR-13.18.27.3-3,
      *>    2014-SR-8.4.5.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.4 GR3 (GLOBAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(4) VALUE "ABCD".
       01 B-ITEM REDEFINES A-ITEM PIC X(4) GLOBAL.
       PROCEDURE DIVISION.
           CALL "INNERP"
           DISPLAY A-ITEM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY B-ITEM
           MOVE "WXYZ" TO B-ITEM
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
