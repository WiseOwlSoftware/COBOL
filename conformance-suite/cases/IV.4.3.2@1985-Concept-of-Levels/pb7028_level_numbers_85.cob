      *>--- conformance-case
      *> id: pb7028_level_numbers_85
      *> rules: [1985-SR-IV.4.3.2.1-p1, 1985-GR-IV.4.3.2.1-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.4.3.2.1 p1 (cite.py: OK): "A system
      *> of level-numbers shows the organization of elementary items
      *> and group items. Since records are the most inclusive data
      *> items, level-numbers for records start at 01. Less inclusive
      *> data items are assigned higher (not necessarily successive)
      *> level-numbers not greater in value than 49. There are special
      *> level-numbers, 66, 77, and 88, which are exceptions to this
      *> rule (see below)." §1985:IV.4.3.2.1 p5 (cite.py: OK):
      *> "Entries that specify noncontiguous data items, which are not
      *> subdivisions of other items, and are not themselves
      *> subdivided, have been assigned the special level-number 77."
      *> The record REC has the levels 01, 02, 10 and 49 (not
      *> successive; 49 is the highest ordinary level-number), The
      *> level-05 items A and B of the record REC2 are renamed by the
      *> level-number 66 item AB. The noncontiguous elementary item NC
      *> (level 77) is no part of any record. A level-88
      *> condition-name follows A.
      *> Derivation: the group nesting makes L49 a subdivision of L10,
      *> which is a subdivision of L2, a subdivision of REC; L49 holds
      *> Z (A). The renaming AB covers A through B, so it shows the
      *> two characters XY (B). The item NC, outside every record,
      *> holds N (C). The condition-name IS-X is true because A holds
      *> X (D).
      *> How it can fail: a compiler that refuses a gap in the
      *> level-numbers or a 49-level item, takes the level 77 for a
      *> subdivision of the previous record, or does not accept the
      *> level 66 or 88 entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028LVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  NC PIC X VALUE "N".
       01  REC.
           02  L2.
               10  L10.
                   49  L49 PIC X VALUE "Z".
       01  REC2.
           05  A PIC X VALUE "X".
               88  IS-X VALUE "X".
           05  B PIC X VALUE "Y".
       66  AB RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " L49.
           DISPLAY "B " AB.
           DISPLAY "C " NC.
           IF IS-X DISPLAY "D COND".
           STOP RUN.
