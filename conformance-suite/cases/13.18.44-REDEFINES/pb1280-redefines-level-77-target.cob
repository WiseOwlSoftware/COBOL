      *>--- conformance-case
      *> id: pb1280-redefines-level-77-target
      *> rules: [SR-13.18.44.3-2, 2014-SR-13.18.44.2-2,
      *>    2002-SR-13.16.42.2-2, 1985-SR-VI.5.10.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_same_level_numbers
      *> source-format: fixed
      *>---
      *> kb/Work PB1280 - SR2 - a level-77 data-name-2 and a level-01 subject (both roots, so name resolution alone cannot tell them apart).
      *>   cite.py --check 13.18.44.3 "The level-numbers of data-name-2 and the subject of the entry shall be identical" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC X(4) VALUE "ABCD".
<<     01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
