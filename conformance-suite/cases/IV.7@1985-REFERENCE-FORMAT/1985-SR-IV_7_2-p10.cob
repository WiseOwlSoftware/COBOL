      *>--- conformance-case
      *> id: 1985-SR-IV_7_2-p10
      *> rules: [1985-SR-IV.7.2-p10, 1985-SR-IV.7.2-p6]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test puts program text past
      *> column 72, and "Area B occupies a finite number of character
      *> positions specified by the implementor" (§1985:C.2 item 7), so
      *> where margin R lies is the implementor's. No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:IV.7.2 p10; §1985:IV.7.2 p6 (REFERENCE FORMAT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination DOC-A.1-158 (margin R is immediately to the right
      *> of character position 72; area B ends at 72), not on the rule
      *> alone. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
      * 1985 IV.7.2 margins and areas: area A = 8-11, area B from
      * 12 to margin R (72); cols 73-80 are past margin R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " A                                               "Z".
           STOP RUN.
