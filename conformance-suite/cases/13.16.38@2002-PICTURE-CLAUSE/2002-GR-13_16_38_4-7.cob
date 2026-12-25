      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-7
      *> rules: [2002-GR-13.16.38.4-7, 2014-GR-13.18.40.4-7,
      *>    2014-SR-13.18.40.5-p6, 2002-SR-13.16.38.5-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR7 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZSUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC ZZZ9.
       01 B PIC ***.**.
       01 C PIC ZZZ.ZZ.
       01 D PIC **,**9.
       01 E PIC ZZZ.ZZ.
       PROCEDURE DIVISION.
           MOVE 42 TO A
           MOVE 0 TO B
           MOVE 0 TO C
           MOVE 7 TO D
           MOVE 0.05 TO E
           DISPLAY "[" A "]"
           DISPLAY "[" B "]"
           DISPLAY "[" C "]"
           DISPLAY "[" D "]"
           DISPLAY "[" E "]"
           STOP RUN.
