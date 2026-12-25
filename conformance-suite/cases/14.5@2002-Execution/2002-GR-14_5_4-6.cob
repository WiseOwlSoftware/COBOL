      *>--- conformance-case
      *> id: 2002-GR-14_5_4-6
      *> rules: [2002-GR-14.5.4-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 GR6 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Each reference to G takes the length N gives at that time.
      *> The elements are stored again after N has grown, for the
      *> content above the old count is undefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 L PIC 99 VALUE 0.
       01 G.
          05 E PIC XX OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 5 TO N
           MOVE ALL "-" TO G
           MOVE 3 TO N
           MOVE "ABCDEFGHIJ" TO G
           COMPUTE L = FUNCTION LENGTH (G)
           MOVE L TO L-E
           DISPLAY L-E
           DISPLAY G
           MOVE 5 TO N
           MOVE "KLMNOPQRSTUV" TO G
           DISPLAY G
           COMPUTE L = FUNCTION LENGTH (G)
           MOVE L TO L-E
           DISPLAY L-E
           STOP RUN.
