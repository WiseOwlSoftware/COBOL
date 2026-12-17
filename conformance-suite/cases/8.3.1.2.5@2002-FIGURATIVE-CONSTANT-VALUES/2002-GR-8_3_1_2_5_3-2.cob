      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_5_3-2
      *> rules: [2002-GR-8.3.1.2.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.5.3 GR2 (Figurative constant values). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-PLAIN PIC X(5).
       01 W-JUST  PIC X(5) JUSTIFIED RIGHT.
       01 W-VAL   PIC X(5) VALUE ALL "XYZ".
       PROCEDURE DIVISION.
           MOVE ALL "AB" TO W-PLAIN
           MOVE ALL "AB" TO W-JUST
           DISPLAY "[" W-PLAIN "]"
           DISPLAY "[" W-JUST "]"
           DISPLAY "[" W-VAL "]"
           DISPLAY "[" SPACE "]"
           DISPLAY "[" ALL "XY" "]"
           STOP RUN.
