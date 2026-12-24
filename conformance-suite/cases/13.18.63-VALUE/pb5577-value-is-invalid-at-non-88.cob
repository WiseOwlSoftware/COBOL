      *>--- conformance-case
      *> id: pb5577-value-is-invalid-at-non-88
      *> rules: [SR-13.18.63.3-33, FMT-13.18.31.2,
      *>    2014-SR-13.18.63.2-28, 2002-SR-13.16.61.2-25]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-value-is-invalid-at-non-88-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR33: "Formats 3 and 5 may be specified only when
      *> the level-number of the subject of the entry is 88."
      *> (§2002:13.16.61.2 SR25 and §2014:13.18.63.2 SR28 say the same.)
      *> This leg: format 5 (the IS INVALID phrase) at level 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
<<        05 WS-A PIC X VALUE "A" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
