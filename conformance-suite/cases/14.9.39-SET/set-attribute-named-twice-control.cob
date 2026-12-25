      *>--- conformance-case
      *> id: set-attribute-named-twice-control
      *> rules: [SR-14.9.39.3-15, 2014-SR-14.9.35.2-15,
      *>    2002-SR-14.8.35.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> requires: [A.4.2]
      *>---
      *> Control of set-attribute-named-twice: two different screen-
      *> attributes have a setting each.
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
           SET SCR-F ATTRIBUTE BLINK ON UNDERLINE OFF
           DISPLAY "DONE"
           STOP RUN.
