      *>--- conformance-case
      *> id: 2002-FMT-14_8_19_1
      *> rules: [2002-FMT-14.8.19.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.1 (INITIALIZE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  NUM-ITEM  PIC 9(3).
           05  ALN-ITEM  PIC X(3).
       PROCEDURE DIVISION.
           INITIALIZE GRP REPLACING INDEX DATA BY 5.
           STOP RUN.
