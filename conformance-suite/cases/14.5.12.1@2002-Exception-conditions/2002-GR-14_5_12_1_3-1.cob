      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-1
      *> rules: [2002-GR-14.5.12.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.3 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 Y PIC 9 VALUE 2.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO X
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR TAKEN"
           END-ADD
           MOVE X TO X-E
           DISPLAY X-E
           ADD 1 TO Y
               ON SIZE ERROR
                   DISPLAY "WRONG"
           END-ADD
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
