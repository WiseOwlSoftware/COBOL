      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-1
      *> rules: [2002-GR-14.8.11.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.3 GR1 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A          PIC 99   VALUE 4.
       01  B          PIC 99   VALUE 10.
       01  Q          PIC 9V9  VALUE 0.
       01  R          PIC 99   VALUE 0.
       01  E          PIC Z9.9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE A INTO B GIVING Q
           MOVE Q TO E
           DISPLAY E
           DIVIDE B BY A GIVING Q
           MOVE Q TO E
           DISPLAY E
           DIVIDE 2 INTO 9 GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           DIVIDE 36 BY A GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
