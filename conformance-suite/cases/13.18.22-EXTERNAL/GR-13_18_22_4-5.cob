      *>--- conformance-case
      *> id: GR-13_18_22_4-5
      *> rules: [GR-13.18.22.4-5, 2014-GR-13.18.22.3-3, GR-8.6.3-p1,
      *>    GR-8.6.3-p7, 2014-GR-8.3.1.1.1-p8, 2014-GR-8.6.2-p1,
      *>    2014-GR-8.6.2-p7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.4 GR5 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A IS EXTERNAL AS "SHAREDREC" PIC X(5).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO REC-A
           CALL "SUBPROG"
           DISPLAY REC-A
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-B IS EXTERNAL AS "SHAREDREC" PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY REC-B
           MOVE "WORLD" TO REC-B
           GOBACK.
       END PROGRAM SUBPROG.
