      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-L2_2
      *> rules: [2014-SR-14.8.1.2.1-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.2.1 SRL2.2 (Elementary items). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC $Z9.99 LOCALE IS LA SIZE IS 8.
       PROCEDURE DIVISION.
       M.
           CALL "S" AS NESTED USING A
           DISPLAY "END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC $Z9.99 LOCALE IS LA SIZE IS 9.
       PROCEDURE DIVISION USING F.
           GOBACK.
       END PROGRAM S.
       END PROGRAM LCN.
