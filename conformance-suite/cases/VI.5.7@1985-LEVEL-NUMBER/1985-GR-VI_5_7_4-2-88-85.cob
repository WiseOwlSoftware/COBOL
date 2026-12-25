      *>--- conformance-case
      *> id: 1985-GR-VI_5_7_4-2-88-85
      *> rules: [1985-GR-VI.5.7.4-2]
      *> flag: {kind: syntax, at: [85], why: "the entry is in the text"}
      *> control: 1985-SR-VI_5_3_3-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.4 GR2c: "Level-number 88 is assigned to entries
      *> which define condition-names associated with a conditional
      *> variable and can be used only as described by format 3 of the
      *> data description entry." The marked entry of level 88 has a
      *> PICTURE clause and no VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LEVEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FIRST-ITEM PIC X VALUE "F".
       77  N77 PIC X VALUE "N".
       01  R.
           05  R1.
               49  A PIC X VALUE "A".
           05  B PIC X VALUE "B".
<<             88  B-IS-B PIC X.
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
