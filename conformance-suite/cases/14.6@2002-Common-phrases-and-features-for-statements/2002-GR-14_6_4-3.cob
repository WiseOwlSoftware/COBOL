      *>--- conformance-case
      *> id: 2002-GR-14_6_4-3
      *> rules: [2002-GR-14.6.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.4 GR3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X = 9.9
               ON SIZE ERROR DISPLAY "A SIZE"
               NOT ON SIZE ERROR DISPLAY "A OK"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X ROUNDED = 9.4
               ON SIZE ERROR DISPLAY "B SIZE"
               NOT ON SIZE ERROR DISPLAY "B OK"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X ROUNDED = 9.5
               ON SIZE ERROR DISPLAY "C SIZE"
               NOT ON SIZE ERROR DISPLAY "C OK"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           MOVE 5 TO X
           ADD 5 TO X
               ON SIZE ERROR DISPLAY "D SIZE"
               NOT ON SIZE ERROR DISPLAY "D OK"
           END-ADD
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
