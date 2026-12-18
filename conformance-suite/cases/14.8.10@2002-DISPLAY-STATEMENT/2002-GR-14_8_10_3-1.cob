      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-1
      *> rules: [2002-GR-14.8.10.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR1 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 X PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY "A" X "B"
           DISPLAY "[" G "]"
           MOVE 2 TO N
           MOVE "PQ" TO G
           DISPLAY "[" G "]"
           STOP RUN.
