      *>--- conformance-case
      *> id: GR-14_5_3_3-1
      *> rules: [GR-14.5.3.3-1, GR-14.5.1-p1, GR-14.5.2-p2,
      *>    GR-14.5.3.1-p1, SR-14.5.1-p6, 2014-GR-14.5.2.2-1,
      *>    2014-SR-14.5-p6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.5.3.3 GR1 (Scope of statements). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Y PIC 9 VALUE 0.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 2 TO X MOVE X TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E DISPLAY "END"
           STOP RUN.
