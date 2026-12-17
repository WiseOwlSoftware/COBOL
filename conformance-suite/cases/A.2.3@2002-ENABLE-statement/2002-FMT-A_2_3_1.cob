      *>--- conformance-case
      *> id: 2002-FMT-A_2_3_1
      *> rules: [2002-FMT-A.2.3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.1 (ENABLE statement). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENATEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD1 FOR I-O
           SYMBOLIC TERMINAL IS CD1-TERM.
       PROCEDURE DIVISION.
           ENABLE I-O CD1.
           STOP RUN.
