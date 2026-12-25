      *>--- conformance-case
      *> id: 1985-GR-VI_5_5_4-2-filler-85
      *> rules: [1985-GR-VI.5.5.4-2]
      *> flag: {kind: syntax, at: [85], why: "the statement is in the
      *>    text"}
      *> control: 1985-SR-VI_5_3_3-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.4 GR2: "Under no circumstances can a FILLER item
      *> be referred to explicitly." The marked MOVE statement names
      *> FILLER as its receiving item.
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
<<         MOVE "Z" TO FILLER.
           DISPLAY R.
           STOP RUN.
