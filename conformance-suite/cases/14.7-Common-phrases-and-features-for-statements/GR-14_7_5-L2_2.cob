      *>--- conformance-case
      *> id: GR-14_7_5-L2_2
      *> rules: [GR-14.7.5-L2.2, SR-8.3.2.4.3-p1, 2014-GR-14.7.4-L2.2,
      *>    2014-SR-8.3.1.1.3.2-p1, GR-14.7.5-L2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.5 GRL2.2 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIZEERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 90.
       01  B PIC 999 VALUE 900.
       01  A-E PIC Z9.
       01  B-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 20 TO A B
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO ERROR"
           END-ADD
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
