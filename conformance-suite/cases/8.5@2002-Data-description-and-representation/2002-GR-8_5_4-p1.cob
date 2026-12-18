      *>--- conformance-case
      *> id: 2002-GR-8_5_4-p1
      *> rules: [2002-GR-8.5.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.4 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N           PIC 9 VALUE 5.
       01  G.
           05  E       PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  T           PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "Q" TO G
           MOVE 0 TO N
           DISPLAY "[" G "]"
           MOVE G TO T
           DISPLAY "[" T "]"
           MOVE 2 TO N
           DISPLAY "[" G "]"
           STOP RUN.
