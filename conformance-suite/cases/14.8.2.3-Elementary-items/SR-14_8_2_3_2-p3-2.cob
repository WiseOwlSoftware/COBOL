      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p3-2
      *> rules: [SR-14.8.2.3.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (Elementary items). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2023 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           CALL "OBFS" AS NESTED USING BY REFERENCE W
           DISPLAY "RAN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L.
       P.
           GOBACK.
       END PROGRAM OBFS.
       END PROGRAM OBF.
