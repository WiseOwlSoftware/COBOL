      *>--- conformance-case
      *> id: pb1280-redefines-external-larger
      *> rules: [SR-13.18.44.3-8, 2014-SR-13.18.44.2-8,
      *>    2002-SR-13.16.42.2-9, 1985-SR-VI.5.10.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_larger_a_level_1_internal_item
      *> source-format: fixed
      *>---
      *> kb/Work PB1280 - SR8 - a level-1 data-name-2 WITH the EXTERNAL clause does not exempt a larger redefiner.
      *>   cite.py --check 13.18.44.3 "The storage area required for the subject of the entry shall not be larger than the storage area required" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) EXTERNAL.
<<     01 B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
