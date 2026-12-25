      *>--- conformance-case
      *> id: global_screen_name
      *> rules: [2002-SR-13.16.25.2-1, 2002-GR-13.16.25.3-1,
      *>    GR-8.4.6.2.2-p1, 2002-GR-8.4.5.1.1-p1, GR-13.18.27.4-1,
      *>    2014-GR-13.18.27.3-1, SR-13.18.27.3-1, 2002-GR-8.3.1.1.1-p2,
      *>    2014-SR-13.18.27.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.2 p1, §2002:8.4.5.1.1 p1: a screen-name
      *> "described with a GLOBAL clause is a global name".
      *> §2023:13.18.27.3 SR1c and the 2014 text allow the clause in the
      *> same entry.
      *> §2002:13.16.25.2 SR1c: the GLOBAL clause may be specified
      *> in "A screen-description entry whose level-number is 1";
      *> the other entries of the list are in g2-global-cd-
      *> constant. §2002:13.16.25.3 GR1: the name is global, so the
      *> contained program names the screen without describing it.
      *> No screen is shown, since what a terminal shows is not
      *> output of the run: the SET of its attribute stands where K
      *> is 2, and K is 1.
      *> Fails if the clause is refused, or if the screen-name is
      *> unknown in the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLOBSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 IS GLOBAL VALUE 1.
       SCREEN SECTION.
       01  SCR IS GLOBAL.
           05  LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "GLOBSCI"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLOBSCI.
       PROCEDURE DIVISION.
       INNER-PARA.
           IF K = 2
               SET SCR ATTRIBUTE HIGHLIGHT OFF
           ELSE
               DISPLAY "SCREEN NAMED"
           END-IF
           EXIT PROGRAM.
       END PROGRAM GLOBSCI.
       END PROGRAM GLOBSCR.
