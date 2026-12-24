      *>--- conformance-case
      *> id: 2014-SR-14_8_2_2-L3_1
      *> rules: [2014-SR-14.8.2.2-L3.1]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.2 SRL3.1 (Returning items). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.8.2.2-L3.1: two locale-names with one external
      *> identification match
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE UU IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(5).99 LOCALE IS US SIZE IS 20.
       PROCEDURE DIVISION.
           CALL "LOCSAMES" AS NESTED RETURNING A
           DISPLAY "MATCHED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSAMES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(5).99 LOCALE IS UU SIZE IS 20.
       PROCEDURE DIVISION RETURNING R.
       P-1.
           MOVE 1.5 TO R
           GOBACK.
       END PROGRAM LOCSAMES.
       END PROGRAM LOCSAME.
