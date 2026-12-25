      *>--- conformance-case
      *> id: ec_screen_selects_a_declarative
      *> rules: [GR-14.6.13.1.1-p6, 2014-GR-14.6.12.1-p5,
      *>    2002-GR-14.5.12.1-p5]
      *> accept: {from: 2002}
      *> requires: [A.4.2, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1: "Exception-names are organized into a
      *> hierarchy of three levels for purposes of enabling
      *> checking, selecting a declarative, and reporting the
      *> exception that occurred." EC-SCREEN is a level-2 name and
      *> EC-SCREEN-LINE-NUMBER a level-3 name under it. The other
      *> level-2 names stand in
      *> suite14_level_2_names_select_declaratives; EC-SCREEN
      *> belongs to the screen facility.
      *> Checking is enabled by the level-2 name, the declarative names
      *> it, and the condition raised is the level-3 one, which
      *> EXCEPTION-STATUS reports.
      *> Fails if the hierarchy has no EC-SCREEN, or if its level-3
      *> condition does not select its declarative.
       >>TURN EC-SCREEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN.
       S1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "SCREEN: " ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-SCREEN-LINE-NUMBER
           DISPLAY "DONE"
           STOP RUN.
