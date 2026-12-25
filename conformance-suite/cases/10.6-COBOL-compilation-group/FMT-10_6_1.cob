      *>--- conformance-case
      *> id: FMT-10_6_1
      *> rules: [FMT-10.6.1, GR-10.2-p1, GR-10.2-p2, GR-10.2-p4,
      *>    GR-10.3-p3, GR-14.6.2.2-p4, GR-14.6.1-p2, 2014-FMT-10.6.1,
      *>    FMT-11.10.2, 2014-GR-10.2-p2, 2014-GR-10.2-p4,
      *>    2014-GR-10.3-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:10.6.1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           CALL "OTHERPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "SUB " CNT-E
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
       PROGRAM-ID. OTHERPROG.
       PROCEDURE DIVISION.
           DISPLAY "OTHER"
           GOBACK.
       END PROGRAM OTHERPROG.
