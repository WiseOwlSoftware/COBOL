      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2-p1
      *> rules: [2002-GR-8.3.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2 p1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> DISPLAY N shows an unedited numeric item, whose device form is
      *> the implementor's; the suite requires moving it to a
      *> numeric-edited item before DISPLAY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 NE PIC ZZ9.
       01 X PIC X(3) VALUE "QQQ".
       PROCEDURE DIVISION.
           MOVE 123 TO N
           MOVE N TO NE
           DISPLAY NE
           MOVE "ABC" TO X
           DISPLAY X
           MOVE ZERO TO N
           MOVE N TO NE
           DISPLAY NE
           MOVE ZERO TO X
           DISPLAY X
           STOP RUN.
