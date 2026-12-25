      *>--- conformance-case
      *> id: set-attribute-named-twice
      *> rules: [SR-14.9.39.3-15, 2014-SR-14.9.35.2-15,
      *>    2002-SR-14.8.35.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-attribute-named-twice-control
      *> source-format: fixed
      *> requires: [A.4.2]
      *>---
      *> §2023:14.9.39.3 SR15. The marked SET statement specifies the
      *> screen-attribute BLINK twice, each time with a setting of its
      *> own, as the format lets a statement write several.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETATW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01  SCR.
           05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM W.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET SCR-F ATTRIBUTE BLINK ON BLINK OFF
           DISPLAY "DONE"
           STOP RUN.
