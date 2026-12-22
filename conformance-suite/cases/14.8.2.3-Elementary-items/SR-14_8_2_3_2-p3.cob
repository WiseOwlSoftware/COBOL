      *>--- conformance-case
      *> id: SR-14_8_2_3_2-p3
      *> rules: [SR-14.8.2.3.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2 (Elementary items). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2023 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 TXT PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           CALL "SO" AS NESTED USING BY REFERENCE OBJ
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PARM PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE PARM.
           GOBACK.
       END PROGRAM SO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PARM USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE PARM.
           GOBACK.
       END PROGRAM SX.
       END PROGRAM MAINP.
