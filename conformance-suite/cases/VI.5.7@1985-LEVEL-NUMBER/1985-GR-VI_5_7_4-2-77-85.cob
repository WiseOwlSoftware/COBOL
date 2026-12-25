      *>--- conformance-case
      *> id: 1985-GR-VI_5_7_4-2-77-85
      *> rules: [1985-GR-VI.5.7.4-2]
      *> flag: {kind: syntax, at: [85], why: "the entries are in the
      *>    text", conflict: "N77 of level 77 has a hierarchy under it,
      *>    and N1 of level 05 follows it"}
      *> control: 1985-SR-VI_5_3_3-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.4 GR2: "Special level-numbers have been assigned
      *> to certain entries where there is no real concept of hierarchy:
      *> a. Level-number 77 is assigned to identify noncontiguous
      *> working storage data items". The marked entry of level 05 would
      *> be subordinate to the marked item of level 77 before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LEVEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FIRST-ITEM PIC X VALUE "F".
<<     77  N77 PIC X VALUE "N".
<<         05  N1 PIC X.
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
