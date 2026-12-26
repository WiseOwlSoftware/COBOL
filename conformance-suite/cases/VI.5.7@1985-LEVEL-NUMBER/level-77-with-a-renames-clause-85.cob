      *>--- conformance-case
      *> id: level-77-with-a-renames-clause-85
      *> rules: [1985-GR-VI.5.7.4-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the entry is in the text"}
      *> control: 1985-SR-VI_5_3_3-1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.4 GR2a: "Level-number 77 is assigned to identify
      *> noncontiguous working storage data items, noncontiguous linkage
      *> data items, and can be used only as described by format 1 of
      *> the data description entry." The RENAMES clause is format 2.
      *> The marked entry of level 77 has it.
      *> Fails if the compiler takes a RENAMES clause at any level.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006LV.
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
<<     77  AB RENAMES R1 THRU B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FIRST-ITEM N77.
           DISPLAY R.
           DISPLAY AB.
           IF B-IS-B DISPLAY "B IS B" ELSE DISPLAY "B IS NOT B".
           MOVE "Z" TO C.
           DISPLAY R.
           STOP RUN.
