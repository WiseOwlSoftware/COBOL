      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-1
      *> rules: [2002-SR-13.16.38.2-1, 2014-SR-13.16.2-11,
      *>    2014-SR-13.18.40.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR1 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2191 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP PIC X(4).
           05  FLD-A PIC X(2) VALUE "AB".
           05  FLD-B PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           DISPLAY GRP.
           STOP RUN.
