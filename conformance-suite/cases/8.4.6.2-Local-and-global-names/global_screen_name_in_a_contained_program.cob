      *>--- conformance-case
      *> id: global_screen_name_in_a_contained_program
      *> rules: [GR-8.4.6.2.2-p1, 2014-GR-8.4.5.1.1-p1,
      *>    2002-GR-8.4.5.1.1-p1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> Control of local-screen-name-in-a-contained-program.
      *> §2023:8.4.6.2.2 (§2014:8.4.5.1.1, §2002:8.4.5.1.1): a
      *> screen-name described with the GLOBAL clause is a global
      *> name, and so is GSUB, a screen-name subordinate to it: the
      *> contained program names both. No screen is
      *> shown: the SET statements stand where K is 2, and K is 1.
      *> Fails if either screen-name is unknown in the contained
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 IS GLOBAL VALUE 1.
       SCREEN SECTION.
       01  GSCR IS GLOBAL.
           05  GSUB LINE 1 COLUMN 1 VALUE "GLOBAL".
       01  LSCR.
           05  LINE 2 COLUMN 1 VALUE "LOCAL".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SCRINNC"
           IF K = 2
               SET LSCR ATTRIBUTE HIGHLIGHT OFF
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRINNC.
       PROCEDURE DIVISION.
       MAIN-P.
           IF K = 2
               SET GSCR ATTRIBUTE HIGHLIGHT OFF
               SET GSUB ATTRIBUTE HIGHLIGHT OFF
           ELSE
               DISPLAY "SCREEN NAMED"
           END-IF
           GOBACK.
       END PROGRAM SCRINNC.
       END PROGRAM SCRLOCC.
