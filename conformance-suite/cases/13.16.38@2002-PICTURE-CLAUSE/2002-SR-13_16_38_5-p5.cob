      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p5
      *> rules: [2002-SR-13.16.38.5-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p5 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +999.
       01 B PIC 999-.
       01 C PIC -999.
       01 D PIC 999+.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -12 TO A
           DISPLAY "[" A "]"
           MOVE 12 TO A
           DISPLAY "[" A "]"
           MOVE -12 TO B
           DISPLAY "[" B "]"
           MOVE 12 TO B
           DISPLAY "[" B "]"
           MOVE -5 TO C
           DISPLAY "[" C "]"
           MOVE 5 TO C
           DISPLAY "[" C "]"
           MOVE 7 TO D
           DISPLAY "[" D "]"
           MOVE -7 TO D
           DISPLAY "[" D "]"
           STOP RUN.
