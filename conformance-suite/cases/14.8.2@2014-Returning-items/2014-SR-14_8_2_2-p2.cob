      *>--- conformance-case
      *> id: 2014-SR-14_8_2_2-p2
      *> rules: [2014-SR-14.8.2.2-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.2 p2 (Returning items). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 1(4) USAGE BIT.
       01 Y PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
       P1.
           CALL "SA" AS NESTED RETURNING X
           DISPLAY "TO-ALIGNED=" X
           CALL "SB" AS NESTED RETURNING Y
           DISPLAY "FROM-ALIGNED=" Y
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SA COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"1010" TO R
           GOBACK.
       END PROGRAM SA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SB COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"0110" TO R
           GOBACK.
       END PROGRAM SB.
       END PROGRAM RALIGN.
