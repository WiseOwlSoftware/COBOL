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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 X PIC X(3) VALUE "QQQ".
       PROCEDURE DIVISION.
           MOVE 123 TO N
           DISPLAY N
           MOVE "ABC" TO X
           DISPLAY X
           MOVE ZERO TO N
           DISPLAY N
           STOP RUN.
