      *>--- conformance-case
      *> id: 2002-SR-8_5_1_2_1-p2
      *> rules: [2002-SR-8.5.1.2.1-p2, SR-8.5.1.3.2-p2,
      *>    1985-SR-IV.4.3.2.1-p2, 2014-SR-8.5.1.2.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_5_1_2_1-p2-control
      *>---
      *> §2002:8.5.1.2.1 p2 (Levels). A refusal: the rule forbids line 7
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2771 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 A PIC X VALUE "A".
<<         03 B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
