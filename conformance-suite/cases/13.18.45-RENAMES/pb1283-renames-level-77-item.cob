      *>--- conformance-case
      *> id: pb1283-renames-level-77-item
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>    2002-SR-13.16.43.2-5, 1985-SR-VI.5.11.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1283-renames-level-77-item-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR5: "Neither data-name-2 nor data-name-3 shall
      * refer to an entry that is described with level-number 1, 66, 77,
      * or 88." (§2002:13.16.43.2 SR5 and §2014:13.18.45.2 SR5 say the
      * same.)
      * This leg: data-name-2 is a level 77 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 Z PIC X(2) VALUE "ZZ".
<<     66 X1 RENAMES Z.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
