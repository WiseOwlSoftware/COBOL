      *>--- conformance-case
      *> id: level-number-00-85
      *> rules: [1985-SR-IV.7.4-p6, 1985-SR-VI.5.3.3-1,
      *>    1985-SR-VI.5.7.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: level-number-00-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.4 p6: "A level-number has a value taken from the set
      *> of values 01, 02, ... , 49, 66, 77, 88". §1985:VI.5.3.3 SR1:
      *> "Level-number in format 1 may be any number from 01 through 49
      *> or 77." §1985:VI.5.7.3 SR3: "Data description entries in the
      *> Working-Storage Section and Linkage Section must have
      *> level-numbers 01 through 49". The marked entry has the
      *> level-number 00. Fails if only a level-number above 49 is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV00.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         00  G-1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
