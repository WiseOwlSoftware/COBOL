      *>--- conformance-case
      *> id: GR-13_18_60_4-13
      *> rules: [GR-13.18.60.4-13, 2014-FMT-13.18.60.1,
      *>    2014-GR-13.18.60.3-12, 2014-GR-14.6.8.1-2,
      *>    2014-GR-14.6.8.2-1, DOC-A.3-22, 2002-GR-13.16.58.3-12,
      *>    GR-14.6.8.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR13 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FX USAGE FLOAT-EXTENDED.
       01 RES PIC -9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -25 TO FS
           MOVE FS TO FL
           MOVE FL TO FX
           IF FX = FS
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           IF FX < 0
               DISPLAY "SIGNED"
           ELSE
               DISPLAY "UNSIGNED"
           END-IF
           MOVE FX TO RES
           DISPLAY RES
           STOP RUN.
