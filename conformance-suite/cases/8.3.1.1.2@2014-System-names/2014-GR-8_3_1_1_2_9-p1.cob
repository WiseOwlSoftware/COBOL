      *>--- conformance-case
      *> id: 2014-GR-8_3_1_1_2_9-p1
      *> rules: [2014-GR-8.3.1.1.2.9-p1, 2014-FMT-12.3.6.1,
      *>    2014-SR-12.3.6.2-32, SR-12.3.7.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.2.9 p1 (System-names). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2257 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:12.3.7.3 SR32 has the same words. WiseOwl COBOL has no
      *> physical-structure-name. Both rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHYSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE S1 IS VSTRING.
       PROCEDURE DIVISION.
           STOP RUN.
