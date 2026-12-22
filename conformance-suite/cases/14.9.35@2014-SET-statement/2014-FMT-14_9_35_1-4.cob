      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1-4
      *> rules: [2014-FMT-14.9.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.1 (SET statement). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF091.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E9 PIC X OCCURS 5 INDEXED BY I9.
       01 P9 PIC 9.
       01 C9 PIC X VALUE "n".
           88 C9-Y VALUE "y" FALSE IS "n".
       PROCEDURE DIVISION.
       MAIN-P.
           SET C9-Y TO TRUE FALSE
           DISPLAY C9
           STOP RUN.
