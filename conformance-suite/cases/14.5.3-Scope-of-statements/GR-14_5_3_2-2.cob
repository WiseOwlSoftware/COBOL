      *>--- conformance-case
      *> id: GR-14_5_3_2-2
      *> rules: [GR-14.5.3.2-2, GR-14.5.1-p1, GR-14.5.1-p2,
      *>    GR-14.5.1-p4, GR-14.5.3.1-p1, SR-14.5.3.2-p1,
      *>    2014-GR-14.5.2.1-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.5.3.2 GR2 (Scope of statements). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 5.
       01  B-E PIC X.
       PROCEDURE DIVISION.
           IF A = 1
              ADD 1 TO B ON SIZE ERROR DISPLAY "ERR"
           END-IF
           DISPLAY "AFTER1"
           MOVE B TO B-E
           DISPLAY "B=" B-E
           MOVE 0 TO A
           IF A = 1
              ADD 1 TO B ON SIZE ERROR DISPLAY "ERR"
           END-IF
           DISPLAY "AFTER2"
           MOVE B TO B-E
           DISPLAY "B=" B-E
           STOP RUN.
