      *>--- conformance-case
      *> id: 2002-GR-13_16_18_3-1
      *> rules: [2002-GR-13.16.18.3-1, 2014-GR-13.18.20.3-1,
      *>    GR-13.18.20.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "FILLER is
      *>    written as the operand of a DISPLAY statement, which the
      *>    source text shows"}
      *> control: suite02_filler_item_in_its_group
      *> source-format: fixed
      *>---
      *> §2002:13.16.18.3 GR1 (Entry-name clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 FILLER PIC X VALUE "A".
           05 NAMED PIC X VALUE "B".
       PROCEDURE DIVISION.
<<         DISPLAY FILLER OF REC.
           STOP RUN.
