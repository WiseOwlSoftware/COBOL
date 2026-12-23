      *>--- conformance-case
      *> id: 2014-SR-14_8_2_2-L3_2
      *> rules: [2014-SR-14.8.2.2-L3.2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.2 SRL3.2 (Returning items). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.8.2.2-L3.2: a bit group matches an elementary
      *> boolean of usage bit with as many positions, on RETURNING
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITRET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 G1 PIC 1(4).
          05 G2 PIC 1(4).
       01 E PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
           CALL "BITE" AS NESTED RETURNING G
           DISPLAY G1 " " G2
           CALL "BITG" AS NESTED RETURNING E
           DISPLAY E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING R.
       P-1.
           MOVE B"11000101" TO R
           GOBACK.
       END PROGRAM BITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R GROUP-USAGE BIT.
          05 R1 PIC 1(4).
          05 R2 PIC 1(4).
       PROCEDURE DIVISION RETURNING R.
       P-1.
           MOVE B"0110" TO R1
           MOVE B"0001" TO R2
           GOBACK.
       END PROGRAM BITG.
       END PROGRAM BITRET.
