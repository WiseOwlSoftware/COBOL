      *>--- conformance-case
      *> id: 1985-SR-VI_5_2_2-p1-no-record-85
      *> rules: [1985-SR-VI.5.2.2-p1, 1985-GR-VI.5.7.4-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the entry is in the text"}
      *> control: 1985-SR-VI_5_3_3-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.2.2 p1: "Data elements in working storage which bear
      *> a definite hierarchical relationship to one another must be
      *> grouped into records according to the rules for formation of
      *> record descriptions." The section begins with the marked entry
      *> of level 05, which belongs to no record.
      *> §1985:VI.5.7.4 GR1: "The level-number 01 identifies the first
      *> entry in each record description." The first entry has 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LEVEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     05  FIRST-ITEM PIC X VALUE "F".
       77  N77 PIC X VALUE "N".
       01  R.
           05  R1.
               49  A PIC X VALUE "A".
           05  B PIC X VALUE "B".
               88  B-IS-B VALUE "B".
           05  FILLER PIC X VALUE "-".
           05  C PIC X VALUE "C".
       66  AB RENAMES R1 THRU B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FIRST-ITEM N77.
           DISPLAY R.
           DISPLAY AB.
           IF B-IS-B DISPLAY "B IS B" ELSE DISPLAY "B IS NOT B".
           MOVE "Z" TO C.
           DISPLAY R.
           STOP RUN.
