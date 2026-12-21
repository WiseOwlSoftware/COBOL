      *>--- conformance-case
      *> id: RV-15_15_4-2
      *> rules: [RV-15.15.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.15.4 RV2 (CHAR function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "Z" ALSO "Y", "X".
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION CHAR(1) "]"
           DISPLAY "[" FUNCTION CHAR(1) "]"
           DISPLAY "[" FUNCTION CHAR(2) "]"
           STOP RUN.
