      *>--- conformance-case
      *> id: 2014-FMT-7_2_2_1-5
      *> rules: [2014-FMT-7.2.2.1]
      *> files: [PWLIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.1 (COPY statement). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL9680 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PWLIB REPLACING TRAILING ==OLD== BY NEW.
       PROCEDURE DIVISION.
           DISPLAY X-NEW.
           STOP RUN.
