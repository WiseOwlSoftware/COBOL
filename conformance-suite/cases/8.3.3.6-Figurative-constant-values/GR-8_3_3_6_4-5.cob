      *>--- conformance-case
      *> id: GR-8_3_3_6_4-5
      *> rules: [GR-8.3.3.6.4-5, GR-8.3.3.6.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR5 (Figurative constant values). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE SPACES TO W
           DISPLAY "[" W "]"
           IF W = SPACE
               DISPLAY "ALL SPACE"
           ELSE
               DISPLAY "NOT SPACE"
           END-IF
           INSPECT W TALLYING N FOR ALL SPACE
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
