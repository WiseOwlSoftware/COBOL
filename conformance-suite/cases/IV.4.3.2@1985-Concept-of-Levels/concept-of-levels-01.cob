      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_3_2_1-2
      *> rules: [1985-GR-IV.4.3.2.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.2.1 GR2 (Concept of Levels). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  ITEM-A PIC X(3) VALUE "ONE".
       77  ITEM-B PIC 9(2) VALUE 42.
       01  ITEM-B-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY ITEM-A.
           MOVE ITEM-B TO ITEM-B-E
           DISPLAY ITEM-B-E.
           EXIT PROGRAM.
       END PROGRAM LVL77.
      *>--- test
      *> id: g85_f03_04
      *> rules: [1985-GR-IV.4.3.2.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.2.1 GR3 - the special level-numbers: 66 regroups
      *> items by RENAMES (line 1), 77 describes a noncontiguous item
      *> that is not subdivided (line 2), 88 names a condition on values
      *> of a conditional variable (lines 3-4). Fails if any of the three
      *> entries is refused, if the RENAMES range is wrong, or if a
      *> condition-name tests the wrong value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0304.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N77 PIC 9(3) VALUE 42.
       77  SW PIC 9 VALUE 1.
           88  SW-ON VALUE 1.
           88  SW-OFF VALUE 0 2 THRU 9.
       01  REC.
           05  F-A PIC X VALUE "1".
           05  F-B PIC X VALUE "2".
           05  F-C PIC X VALUE "3".
       66  AB RENAMES F-A THRU F-B.
       01  N77-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY AB.
           MOVE N77 TO N77-E
           DISPLAY N77-E.
           IF SW-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "NOT ON"
           END-IF.
           MOVE 5 TO SW.
           IF SW-OFF
               DISPLAY "OFF"
           ELSE
               DISPLAY "NOT OFF"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F0304.
      *>--- test
      *> id: 1985-GR-IV_4_3_2_1-p5
      *> rules: [1985-GR-IV.4.3.2.1-p5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.2.1 p5 (Concept of Levels). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2771 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.3.2.1-p5 REFUSAL: a level-77 item is not itself
      * subdivided.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L77SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W77.
           05  W77-A         PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W77.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_2_1-p1
      *> rules: [1985-SR-IV.4.3.2.1-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.2.1 p1 (Concept of Levels). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1746 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.3.2.1-p1 REFUSAL: level-numbers of less inclusive
      * items are not greater than 49 (66, 77, 88 excepted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           50  G1            PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
      *>--- test
      *> id: pb5924-level-numbers-non-successive-85
      *> rules: [1985-SR-IV.4.3.2.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.2.1 (cite.py: OK): "must be described using identical level-numbers"
      *> Identical, non-successive level-numbers greater than the
      *> group's (05/10, 07/49) describe the record as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A.
               10  A1        PIC X VALUE "1".
               10  A2        PIC X VALUE "2".
           05  B             PIC X VALUE "B".
       01  H.
           07  H1            PIC XX VALUE "H1".
           07  H2.
               49  H21       PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           DISPLAY A.
           DISPLAY H.
           EXIT PROGRAM.
       END PROGRAM LVLNSU.
      *>--- test
      *> id: pb5924-level-numbers-not-identical-85
      *> rules: [1985-SR-IV.4.3.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.2.1 (cite.py: OK): "must be described using identical level-numbers"
      *> Two items immediately subordinate to one group carry level
      *> numbers 05 and 03: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A             PIC X VALUE "A".
          03  B              PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
