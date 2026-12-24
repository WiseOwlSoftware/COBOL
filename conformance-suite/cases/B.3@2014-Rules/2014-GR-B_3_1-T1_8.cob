      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_8
      *> rules: [2014-GR-B.3.1-T1.8]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 8 (?). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Aًٌٍَُِّْٰ۪ۖۗۘۙۚۛۜۧۨ۫1Z PIC X(6)
           VALUE "R8-1".
       01 Aۭ۬2Z PIC X(6)
           VALUE "R8-2".
       PROCEDURE DIVISION.
           DISPLAY Aًٌٍَُِّْٰ۪ۖۗۘۙۚۛۜۧۨ۫1Z.
           DISPLAY Aۭ۬2Z.
           STOP RUN.
