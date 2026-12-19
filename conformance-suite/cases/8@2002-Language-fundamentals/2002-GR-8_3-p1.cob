      *>--- conformance-case
      *> id: 2002-GR-8_3-p1
      *> rules: [2002-GR-8.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 8.3:
      *> lexical elements are character-strings and separators; but the
      *> test DISPLAYs unedited numeric items A and B, whose device form
      *> is the implementor's; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEXDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 DA PIC X.
       01 DB PIC X.
       PROCEDURE DIVISION.
           MOVE   1   TO   A   B.
           ADD 2 TO A.
           MOVE A TO DA.
           MOVE B TO DB.
           DISPLAY DA DB.
           DISPLAY "MOVE 1 TO A".
           STOP RUN.
