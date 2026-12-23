      *>--- conformance-case
      *> id: SR-8_8_2-1
      *> rules: [SR-8.8.2-1, GR-8.7.2-T2.1, SR-8.8.2-p1, GR-8.7.2-p1,
      *>    GR-8.7.2-T1.1, GR-8.7.2-T1.2, GR-8.7.2-T1.3,
      *>    2014-SR-8.8.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.2 SR1 (Expressions). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA      PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01  BB      PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01  R1      PIC 1(4) USAGE DISPLAY.
       01  R2      PIC 1(4) USAGE DISPLAY.
       01  R3      PIC 1(4) USAGE DISPLAY.
       01  R4      PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = B-NOT BA
           COMPUTE R2 = (BA B-AND BB)
           COMPUTE R3 = B"1100" B-XOR BB
           COMPUTE R4 = BA B-OR BB
           DISPLAY R1
           DISPLAY R2
           DISPLAY R3
           DISPLAY R4
           STOP RUN.
