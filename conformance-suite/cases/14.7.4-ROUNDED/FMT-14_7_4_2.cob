      *>--- conformance-case
      *> id: FMT-14_7_4_2
      *> rules: [FMT-14.7.4.2, SR-8.10-T1.8, SR-8.10-T2.26,
      *>    SR-8.10-T2.27, SR-8.10-T2.28, SR-8.10-T3.25, SR-8.10-T3.26,
      *>    SR-8.10-T3.27, 2014-SR-8.10-T1.45, 2014-SR-8.10-T1.46,
      *>    2014-SR-8.10-T1.71, 2014-SR-8.10-T1.72, 2014-SR-8.10-T1.73,
      *>    2014-FMT-14.7.3.1, GR-14.7.4.1-p1, DOC-A.3-14,
      *>    2014-SR-8.10-T1.5, 2014-SR-8.10-T1.44, 2014-GR-14.7.3-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-14]
      *> source-format: fixed
      *>---
      *> §2023:14.7.4.2 (ROUNDED phrase). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDMODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9.
       01 E PIC -9.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 2.5
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS NEAREST-EVEN = 3.5
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO = 2.5
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS NEAREST-TOWARD-ZERO = -2.5
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS AWAY-FROM-ZERO = 2.1
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TRUNCATION = -2.7
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-GREATER = -2.7
           MOVE R TO E
           DISPLAY E
           COMPUTE R ROUNDED MODE IS TOWARD-LESSER = -2.1
           MOVE R TO E
           DISPLAY E
           STOP RUN.
