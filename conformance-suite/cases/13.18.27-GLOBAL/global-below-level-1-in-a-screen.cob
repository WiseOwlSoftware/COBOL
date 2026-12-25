      *>--- conformance-case
      *> id: global-below-level-1-in-a-screen
      *> rules: [SR-13.18.27.3-1, 2014-SR-13.18.27.2-1,
      *>    2002-SR-13.16.25.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: global_screen_name
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR1 (§2014:13.18.27.2 SR1, §2002:13.16.25.2
      *> SR1): "The GLOBAL clause may be specified only in the
      *> following entries:" and in the list "c) A screen-description
      *> entry whose level-number is 1."
      *> The clause stands in a screen description entry of level 5. A
      *> compiler that checks the level-number of data description
      *> entries only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBSCR5.
       DATA DIVISION.
       SCREEN SECTION.
       01  SCR.
<<         05  FLD IS GLOBAL LINE 1 COLUMN 1 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
