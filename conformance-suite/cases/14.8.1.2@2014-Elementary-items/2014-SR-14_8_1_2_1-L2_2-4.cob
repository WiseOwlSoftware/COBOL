      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-L2_2-4
      *> rules: [2014-SR-14.8.1.2.1-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.2.1 SRL2.2 (Elementary items). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SSGN1" AS NESTED USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SSGN1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC S9(4).
       PROCEDURE DIVISION USING F.
       P.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM SSGN1.
       END PROGRAM SGN1.
