      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-L2_2-2
      *> rules: [2002-SR-14.7.1.2.2-L2.2, 2014-SR-14.8.1.2.2-L2.2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite02_index_argument_by_content
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.2 SRL2.2 (Elementary items). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1688 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION USING IX.
       END PROGRAM SP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
<<         CALL SP USING BY CONTENT N
           STOP RUN.
       END PROGRAM MAINP.
