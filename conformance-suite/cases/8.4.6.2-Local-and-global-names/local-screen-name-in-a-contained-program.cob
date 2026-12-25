      *>--- conformance-case
      *> id: local-screen-name-in-a-contained-program
      *> rules: [GR-8.4.6.2.2-p2, 2014-GR-8.4.5.1.1-p2,
      *>    2002-GR-8.4.5.1.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "which
      *>    declaration a name refers to is read in the text"}
      *> control: global_screen_name_in_a_contained_program
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.2 (§2014:8.4.5.1.1, §2002:8.4.5.1.1): a
      *> screen-name that is not a global name is a local name, and
      *> "A local name may be referenced only in the source element
      *> in which it is declared" (§2023:8.4.6.2.1). LSCR has no
      *> GLOBAL clause, and the marked line is in the contained
      *> program.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 IS GLOBAL VALUE 1.
       SCREEN SECTION.
       01  GSCR IS GLOBAL.
           05  LINE 1 COLUMN 1 VALUE "GLOBAL".
       01  LSCR.
           05  LINE 2 COLUMN 1 VALUE "LOCAL".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SCRINN"
           IF K = 2
               SET LSCR ATTRIBUTE HIGHLIGHT OFF
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRINN.
       PROCEDURE DIVISION.
       MAIN-P.
           IF K = 2
<<             SET LSCR ATTRIBUTE HIGHLIGHT OFF
           ELSE
               DISPLAY "SCREEN NAMED"
           END-IF
           GOBACK.
       END PROGRAM SCRINN.
       END PROGRAM SCRLOC.
