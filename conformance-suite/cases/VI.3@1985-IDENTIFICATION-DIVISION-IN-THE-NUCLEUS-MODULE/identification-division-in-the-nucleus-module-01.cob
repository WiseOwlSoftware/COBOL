      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_3_1-p1
      *> rules: [1985-GR-VI.3.1-p1]
      *> portable: unverified
      *>---
      *> §1985:VI.3.1 p1 (IDENTIFICATION DIVISION IN THE NUCLEUS
      *> MODULE). A refusal: the rule forbids line 4 of the program
      *> below, and WiseOwl refuses it at 85 with COBOL0900 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> the PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: no IDENTIFICATION DIVISION header; VI.3.1 says the
      * Identification Division is required. Expect: refused at 85.
      * Control: s09-minimal.cob (the same program with the header).
       PROGRAM-ID. S09NOH.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MIN-OK".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_3_2-p1
      *> rules: [1985-GR-VI.3.2-p1]
      *> portable: unverified
      *>---
      *> §1985:VI.3.2 p1 (IDENTIFICATION DIVISION IN THE NUCLEUS
      *> MODULE). A refusal: the rule forbids line 7 of the program
      *> below, and WiseOwl refuses it at 85 with COBOL2987 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> the PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: DATE-WRITTEN before AUTHOR, against the order of
      * presentation of VI.3.2. Expect: refused. Control:
      * s09-id-paragraphs.cob (same paragraphs in format order).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09IDB.
       DATE-WRITTEN. 21 NOV 2026.
       AUTHOR. A PERSON.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "ID-OK".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_3_2-p2
      *> rules: [1985-GR-VI.3.2-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.3.2 p2 (IDENTIFICATION DIVISION IN THE NUCLEUS
      *> MODULE). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: every 1985 Identification Division paragraph in the
      * order of the general format (VI.3.2), comment-entries on one
      * and on two lines. Expect: accepted, DISPLAYs ID-OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09IDP.
       AUTHOR. A PERSON.
       INSTALLATION. SOME SHOP
           SECOND LINE OF THE ENTRY.
       DATE-WRITTEN. 21 NOV 2026.
       DATE-COMPILED. ANYTHING.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "ID-OK".
           EXIT PROGRAM.
       END PROGRAM S09IDP.
