      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L2_3
      *> rules: [2002-GR-14.6.4-L2.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.4 GRL2.3 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 Y PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO X
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR 1"
                   DISPLAY "SIZE ERROR 2"
               NOT ON SIZE ERROR
                   DISPLAY "NOT SIZE ERROR"
           END-ADD
           DISPLAY "AFTER ADD X"
           ADD 1 TO Y
               ON SIZE ERROR
                   DISPLAY "WRONG SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-ADD
           DISPLAY "AFTER ADD Y"
           STOP RUN.
