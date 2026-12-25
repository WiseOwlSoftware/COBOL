      *>--- conformance-case
      *> id: pb1280-redefines-after-picture
      *> rules: [SR-13.16.3-4, SR-13.18.44.3-1, 2014-SR-13.16.2-4,
      *>    2014-SR-13.18.44.2-1, 2014-FMT-13.18.44.1,
      *>    1985-SR-VI.5.3.3-2, 2002-SR-13.14.2-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1280-redefines-after-picture-ok
      *> source-format: fixed
      *>---
      *> kb/Work PB1280 - SR1 - REDEFINES written after PICTURE.
      *>   cite.py --check 13.18.44.3 "The REDEFINES clause shall immediately follow the entry-name clause" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
<<     01 B PIC X(4) REDEFINES A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
