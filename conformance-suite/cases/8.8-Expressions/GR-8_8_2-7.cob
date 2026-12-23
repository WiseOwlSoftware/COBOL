      *>--- conformance-case
      *> id: GR-8_8_2-7
      *> rules: [GR-8.8.2-7, GR-8.7.2-T2.1, SR-8.8.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.2 GR7 (Expressions). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01 Y PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01 Z PIC 1(4) USAGE DISPLAY VALUE B"0110".
       01 R PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           COMPUTE R = X B-OR Y B-AND Z
           DISPLAY R
           COMPUTE R = X B-XOR Y B-AND Z
           DISPLAY R
           COMPUTE R = X B-OR Y B-XOR Z
           DISPLAY R
           COMPUTE R = B-NOT X B-AND Y
           DISPLAY R
           COMPUTE R = (X B-OR Y) B-AND Z
           DISPLAY R
           STOP RUN.
