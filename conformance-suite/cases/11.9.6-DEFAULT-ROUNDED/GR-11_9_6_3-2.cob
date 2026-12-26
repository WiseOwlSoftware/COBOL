      *>--- conformance-case
      *> id: GR-11_9_6_3-2
      *> rules: [GR-11.9.6.3-2, 2014-GR-11.9.5.2-2, 2014-GR-14.7.3.2-4, GR-14.7.4.3-4,
      *>    GR-14.7.4.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.9.6.3 GR2 (DEFAULT ROUNDED clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The ties go away from zero, and 2.2 goes to the nearest integer,
      *> 2: AWAY-FROM-ZERO would give 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9 VALUE 0.
       01 B PIC S9 VALUE 0.
       01 C PIC S9 VALUE 0.
       01 D PIC S9 VALUE 0.
       01 E PIC -9.
       PROCEDURE DIVISION.
           COMPUTE A ROUNDED = 2.5
           COMPUTE B ROUNDED = -2.5
           COMPUTE C ROUNDED = 0.5
           COMPUTE D ROUNDED = 2.2
           MOVE A TO E
           DISPLAY E
           MOVE B TO E
           DISPLAY E
           MOVE C TO E
           DISPLAY E
           MOVE D TO E
           DISPLAY E
           STOP RUN.
