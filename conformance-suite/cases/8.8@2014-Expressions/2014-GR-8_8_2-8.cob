      *>--- conformance-case
      *> id: 2014-GR-8_8_2-8
      *> rules: [2014-GR-8.8.2-8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.2 GR8 (Expressions). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r7 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BS PIC 1(2) VALUE B"10".
       01 BL PIC 1(6).
       PROCEDURE DIVISION.
           COMPUTE BL = B-NOT BS
           DISPLAY "NOT " BL
           COMPUTE BL = B-NOT BS B-OR BS
           DISPLAY "NOTOR " BL
           STOP RUN.
