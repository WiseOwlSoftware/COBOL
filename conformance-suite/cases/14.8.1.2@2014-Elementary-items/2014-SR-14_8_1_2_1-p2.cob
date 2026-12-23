      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-p2
      *> rules: [2014-SR-14.8.1.2.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.2.1 p2 (Elementary items). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL "SO" AS NESTED USING BY REFERENCE P
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PARM PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE PARM.
           GOBACK.
       END PROGRAM SO.
       END PROGRAM MAINP.
