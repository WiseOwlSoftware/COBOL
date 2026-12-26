      *>--- conformance-case
      *> id: SR-13_18_60_3-1
      *> rules: [SR-13.18.60.3-1, 2014-SR-13.18.60.2-1, SR-13.16.3-24,
      *>    2014-SR-13.16.2-24]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR1 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USG88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9(4) USAGE BINARY VALUE 12.
             88 A-TWELVE VALUE 12.
          05 B PIC X(3) VALUE "XYZ".
       66 R RENAMES B.
       01 D PIC 9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           IF A-TWELVE
              DISPLAY "TWELVE"
           ELSE
              DISPLAY "OTHER"
           END-IF
           MOVE A TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE 7 TO A
           IF A-TWELVE
              DISPLAY "TWELVE"
           ELSE
              DISPLAY "OTHER"
           END-IF
           DISPLAY R
           STOP RUN.
