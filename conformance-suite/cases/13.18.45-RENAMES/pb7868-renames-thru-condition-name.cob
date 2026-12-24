      *>--- conformance-case
      *> id: pb7868-renames-thru-condition-name
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>    2002-SR-13.16.43.2-5,
      *>    1985-SR-VI.5.11.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7868-renames-thru-condition-name-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR5: "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry that is described with level-number 1, 66, 77,
      *> or 88." (§2002:13.16.43.2 SR5 and §2014:13.18.45.2 SR5 say the
      *> same.)
      *> This leg: data-name-3 is a level 88 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7868B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "ab".
             88 AON VALUE "ON".
          05 B PIC X(2) VALUE "cd".
       66 R1 RENAMES B.
<<     66 R2 RENAMES A THRU AON OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY R1.
           STOP RUN.
