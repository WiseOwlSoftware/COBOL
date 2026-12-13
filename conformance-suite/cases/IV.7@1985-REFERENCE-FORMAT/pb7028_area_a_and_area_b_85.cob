      *>--- conformance-case
      *> id: pb7028_area_a_and_area_b_85
      *> rules: [1985-SR-IV.7.2-p4, 1985-SR-IV.7.2-p5, 1985-SR-IV.7.3.3-p2, 1985-SR-IV.7.4-p7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: the legal placements of text in area A and area
      *> B of the fixed reference format. §1985:IV.7.2 p4 (cite.py: OK):
      *> "Margin A is between the 7th and 8th character positions of a
      *> line", so area A is character positions 8 to 11 (§1985:IV.7.2
      *> p5, cite.py: OK: "Margin B is between the 11th and 12th
      *> character positions of a line"), and area B begins at position
      *> 12. §1985:IV.7.3.3 p2 (cite.py: OK): "The paragraph header or
      *> paragraph-name starts in area A of any line following the first
      *> line of a division or a section." §1985:IV.7.4 p7 (cite.py: OK):
      *> "In those data description entries that begin with a level-number
      *> 01 or 77, the level-number begins in area A, followed by at least
      *> one space, and then followed with its associated record-name or
      *> item-name, if specified, and appropriate descriptive
      *> information."
      *> The program below starts a level-number 77 at position 8 (the
      *> first of area A), a level-number 01 at position 11 (the last of
      *> area A), paragraph-names P1 and P2 at position 8, P3 at position
      *> 11, and its statements in area B (position 12 and beyond).
      *> Derivation: P1 shows "P1" and performs P2 THRU P3; P2 shows
      *> "P2", P3 (a paragraph begun at position 11, so a paragraph of
      *> the range) shows "P3"; control returns and the last DISPLAY shows
      *> the 77-level item (3) and the 01-level group's item (P).
      *> How it can fail: a compiler that takes position 11 for area B, or
      *> position 12 for area A, rejects or misreads a line below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A1 PIC X VALUE "3".
          01 REC.
              05  F1 PIC X VALUE "P".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "P1".
           PERFORM P2 THRU P3.
           DISPLAY A1 " " F1.
           STOP RUN.
       P2.
           DISPLAY "P2".
          P3.
              DISPLAY "P3".
