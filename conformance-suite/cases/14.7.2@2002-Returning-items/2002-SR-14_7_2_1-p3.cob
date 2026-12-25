      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p3
      *> rules: [2002-SR-14.7.2.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.1 p3 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> R comes back with the count 2: X has 2 and two elements, and
      *> the elements above the count are not read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X.
          05 XN PIC 9.
          05 XT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON XN.
       01  XN-E PIC X.
       PROCEDURE DIVISION.
           MOVE 5 TO XN
           MOVE SPACES TO X
           MOVE 5 TO XN
           CALL "SUBP" RETURNING X
           MOVE XN TO XN-E
           DISPLAY XN-E
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 RN PIC 9.
          05 RT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON RN.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO RN
           MOVE "A" TO RT(1)
           MOVE "B" TO RT(2)
           MOVE "C" TO RT(3)
           MOVE "D" TO RT(4)
           MOVE "E" TO RT(5)
           MOVE 2 TO RN
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
