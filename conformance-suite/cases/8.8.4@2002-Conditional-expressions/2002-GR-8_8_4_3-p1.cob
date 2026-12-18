      *>--- conformance-case
      *> id: 2002-GR-8_8_4_3-p1
      *> rules: [2002-GR-8.8.4.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.3 p1 (Conditional expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Y PIC 9 VALUE 2.
       01 Z PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF (X = 1 OR Y = 5) AND Z = 9
               DISPLAY "P1 TRUE"
           ELSE
               DISPLAY "P1 FALSE"
           END-IF
           IF X = 1 OR (Y = 5 AND Z = 9)
               DISPLAY "P2 TRUE"
           ELSE
               DISPLAY "P2 FALSE"
           END-IF
           IF (X = 2 AND Y = 2) OR (Z = 3 AND X = 1)
               DISPLAY "P3 TRUE"
           ELSE
               DISPLAY "P3 FALSE"
           END-IF
           IF X = 2 AND (Y = 2 OR Z = 3)
               DISPLAY "P4 TRUE"
           ELSE
               DISPLAY "P4 FALSE"
           END-IF
           STOP RUN.
