      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_2-p1
      *> rules: [2014-GR-8.8.1.3.1.3.2-p1, 2014-GR-8.8.1.3.1.3.4-p1,
      *>    2014-GR-11.9.9.2-2, 2014-GR-8.8.1.3.1-1,
      *>    2014-GR-8.8.1.3.1.3.2-2, 2014-GR-8.8.1.3.1.3.2-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.1.3.2 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEVN2.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       01 C PIC 9(31) VALUE 1000000000000000000000000000004.
       01 R PIC 9(31) VALUE 0.
       PROCEDURE DIVISION.
           IF A + .5 = A DISPLAY "CMP2 EQ" ELSE DISPLAY "CMP2 NE".
           IF B + .5 = C DISPLAY "CMP3 EQ" ELSE DISPLAY "CMP3 NE".
           COMPUTE R = FUNCTION INTEGER (A + .5)
           DISPLAY "ARG2 " R
           COMPUTE R = FUNCTION INTEGER (B + .5)
           DISPLAY "ARG3 " R
           COMPUTE R = A + .5
           DISPLAY "MOV2 " R
           COMPUTE R = B + .5
           DISPLAY "MOV3 " R
           STOP RUN.
