      *>--- conformance-case
      *> id: 2002-GR-7-T2_11
      *> rules: [2002-GR-7-T2.11]
      *> accept: [2002]
      *> files: [TURNC.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 11 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: the program must never DISPLAY an
      *> unedited numeric item. Line 12 does DISPLAY X, where X is PIC
      *> 9; the device form of X is the implementor's choice; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       01 X-ED PIC 9.
       01  X-ED-E PIC X.
       PROCEDURE DIVISION.
       COPY TURNC.
           ADD 3 TO X
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-ADD
           MOVE X TO X-ED
           MOVE X-ED TO X-ED-E
           DISPLAY X-ED-E
           STOP RUN.
