      *>--- conformance-case
      *> id: 1985-SR-VI_5_3_3-1-control-85
      *> rules: [1985-SR-VI.5.3.3-1, 1985-GR-VI.5.7.4-2,
      *>    1985-SR-VI.5.2.2-p1, 1985-GR-VI.5.5.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.3 SR1: "Level-number in format 1 may be any number
      *> from 01 through 49 or 77." §1985:VI.5.7.4 GR2: level-numbers
      *> 77, 66 and 88 "can be used only as described by" formats 1, 2
      *> and 3 of the data description entry. §1985:VI.5.2.2 p1: items
      *> with a hierarchical relationship "must be grouped into records
      *> according to the rules for formation of record descriptions".
      *> §1985:VI.5.5.4 GR2: "Under no circumstances can a FILLER item
      *> be referred to explicitly."
      *> The program keeps each of them: levels 01, 05 and 49, a 77, a
      *> 66 with RENAMES, an 88 with VALUE; the first entry of the
      *> section is a record; the FILLER item is seen only in its group.
      *> The control of 1985-SR-VI_5_3_3-1-level-50-85,
      *> 1985-GR-VI_5_7_4-2-66-85, -77-85 and -88-85,
      *> 1985-SR-VI_5_2_2-p1-no-record-85 and
      *> 1985-GR-VI_5_5_4-2-filler-85.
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
           MOVE "Z" TO C.
           DISPLAY R.
           STOP RUN.
