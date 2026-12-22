      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2
      *> rules: [2002-GR-8.5.2.6-2, 2014-GR-8.5.2.7-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 GR2 (Class and category of data items and
      *> literals). A refusal: the rule forbids line 24 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL0844 there; a
      *> compiler that accepts it fails. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. IDXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY X.
       LINKAGE SECTION.
       01 R USAGE INDEX.
       PROCEDURE DIVISION RETURNING R.
           SET X TO 3
           SET R TO X
           GOBACK.
       END FUNCTION IDXF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION IDXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION IDXF + 1
           DISPLAY N
           STOP RUN.
       END PROGRAM MAINP.
