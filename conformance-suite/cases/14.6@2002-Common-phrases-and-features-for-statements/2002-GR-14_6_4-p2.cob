      *>--- conformance-case
      *> id: 2002-GR-14_6_4-p2
      *> rules: [2002-GR-14.6.4-p2, 2014-GR-14.7.4-p2,
      *>    GR-14.7.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 p2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-ADD
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
