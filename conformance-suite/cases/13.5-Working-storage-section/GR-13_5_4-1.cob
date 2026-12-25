      *>--- conformance-case
      *> id: GR-13_5_4-1
      *> rules: [GR-13.5.4-1, GR-13.1-p1, GR-13.5.1-p1, GR-10.5-p2,
      *>    GR-14.6.2.1-p1, GR-14.6.2.3.2-p1, GR-14.6.2.3.3-p1,
      *>    2014-GR-13.5.3-1, GR-8.6.4-p1, GR-8.6.4-p5,
      *>    GR-14.6.2.3.1-p1, GR-13.5.4-3, 2014-GR-8.6.3-p1,
      *>    2014-GR-13.1-p1, 2014-GR-13.5-p1, 2014-GR-14.6.2.1-p1,
      *>    2014-GR-14.6.2.1.2.1-p1, 2014-GR-14.6.2.1.2.2-p1,
      *>    2014-GR-8.6.3-p5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.5.4 GR1 (Working-storage section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBS"
           CALL "SUBS"
           CALL "SUBI"
           CALL "SUBI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "STATIC " CNT-E
           GOBACK.
       END PROGRAM SUBS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBI IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "INITIAL " CNT-E
           GOBACK.
       END PROGRAM SUBI.
       END PROGRAM MAINP.
