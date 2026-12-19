      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-3
      *> rules: [2002-GR-14.8.11.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.3 GR3 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVGR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9 VALUE 0.
       01 X PIC 99 VALUE 50.
       01  Q-E PIC X.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE 2 INTO 7 GIVING Q
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 2 INTO 7 GIVING Q ROUNDED
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 0 INTO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE X TO X-E
           DISPLAY X-E
           DIVIDE 1 INTO 100 GIVING Q
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 3 INTO X
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
