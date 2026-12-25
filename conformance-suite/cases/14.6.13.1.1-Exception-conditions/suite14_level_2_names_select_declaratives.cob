      *>--- conformance-case
      *> id: suite14_level_2_names_select_declaratives
      *> rules: [GR-14.6.13.1.1-p6, 2014-GR-14.6.12.1-p5,
      *>    2002-GR-14.5.12.1-p5, 2014-GR-14.6.12.1.5-T14.91,
      *>    2002-GR-14.5.12.1.5-T14.80, 2014-GR-14.6.12.1.5-T14.63,
      *>    2002-GR-14.5.12.1.5-T14.52, 2002-GR-14.5.12.1.5-T14.2,
      *>    2002-GR-14.5.12.1.5-T14.106, 2014-GR-14.6.12.1.5-T14.21,
      *>    2002-GR-14.5.12.1.5-T14.16, 2014-GR-14.6.12.1.5-T14.79,
      *>    2002-GR-14.5.12.1.5-T14.68, 2014-GR-14.6.12.1.5-T14.124,
      *>    2002-GR-14.5.12.1.5-T14.113, 2014-GR-14.6.12.1.5-T14.47,
      *>    2002-GR-14.5.12.1.5-T14.37, 2002-GR-14.5.12.1.5-T14.11, 2014-DOC-A.4.13-10,
      *>    DOC-A.4.11-25, GR-14.6.13.1.6-T13.2, GR-14.6.13.1.6-T13.18,
      *>    GR-14.6.13.1.6-T13.30, GR-14.6.13.1.6-T13.63,
      *>    GR-14.6.13.1.6-T13.88, GR-14.6.13.1.6-T13.104,
      *>    GR-14.6.13.1.6-T13.116, GR-14.6.13.1.6-T13.142,
      *>    GR-14.6.13.1.6-T13.149, 2002-GR-14.5.12.1.5-T14.117,
      *>    2002-GR-14.5.12.1.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9, A.4.11, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p5: "The highest level, level-1, is the
      *> exception-name EC-ALL."
      *> §2014:14.6.12.1 p5: "The lowest level, level-3, consists of the
      *> level-2 names suffixed by a hyphen and additional characters."
      *> Each level-2 exception-name of the list except EC-SCREEN is
      *> written in a USE statement of its own, and a level-3 name of
      *> each except EC-IMP, whose level-3 names the implementor
      *> chooses, is raised with every condition checked. The
      *> declarative of the level-2 name must run and the status must be
      *> the level-3 name. A compiler that lacks a name, or selects by
      *> the whole name only, fails.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKDTOGH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT.
       S0-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "ARGUMENT: " ST
           RESUME AT NEXT STATEMENT.
       S1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       S1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "BOUND: " ST
           RESUME AT NEXT STATEMENT.
       S2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA.
       S2-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DATA: " ST
           RESUME AT NEXT STATEMENT.
       S3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       S3-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "FLOW: " ST
           RESUME AT NEXT STATEMENT.
       S4 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       S4-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "I-O: " ST
           RESUME AT NEXT STATEMENT.
       S5 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE.
       S5-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "LOCALE: " ST
           RESUME AT NEXT STATEMENT.
       S6 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       S6-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "OO: " ST
           RESUME AT NEXT STATEMENT.
       S7 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER.
       S7-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "ORDER: " ST
           RESUME AT NEXT STATEMENT.
       S8 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW.
       S8-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "OVERFLOW: " ST
           RESUME AT NEXT STATEMENT.
       S9 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       S9-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "PROGRAM: " ST
           RESUME AT NEXT STATEMENT.
       S10 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE.
       S10-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "RANGE: " ST
           RESUME AT NEXT STATEMENT.
       S11 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RAISING.
       S11-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "RAISING: " ST
           RESUME AT NEXT STATEMENT.
       S12 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT.
       S12-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "REPORT: " ST
           RESUME AT NEXT STATEMENT.
       S13 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       S13-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "SIZE: " ST
           RESUME AT NEXT STATEMENT.
       S14 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE.
       S14-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "SORT-MERGE: " ST
           RESUME AT NEXT STATEMENT.
       S15 SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE.
       S15-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "STORAGE: " ST
           RESUME AT NEXT STATEMENT.
       S16 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
       S16-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "USER: " ST
           RESUME AT NEXT STATEMENT.
       S17 SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       S17-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "VALIDATE: " ST
           RESUME AT NEXT STATEMENT.
       S18 SECTION.
           USE AFTER EXCEPTION CONDITION EC-IMP.
       S18-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "IMP: " ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-ARGUMENT-FUNCTION
           RAISE EXCEPTION EC-BOUND-SUBSCRIPT
           RAISE EXCEPTION EC-DATA-CONVERSION
           RAISE EXCEPTION EC-FLOW-GLOBAL-EXIT
           RAISE EXCEPTION EC-I-O-AT-END
           RAISE EXCEPTION EC-LOCALE-INVALID
           RAISE EXCEPTION EC-OO-NULL
           RAISE EXCEPTION EC-ORDER-NOT-SUPPORTED
           RAISE EXCEPTION EC-OVERFLOW-STRING
           RAISE EXCEPTION EC-PROGRAM-NOT-FOUND
           RAISE EXCEPTION EC-RANGE-INVALID
           RAISE EXCEPTION EC-RAISING-NOT-SPECIFIED
           RAISE EXCEPTION EC-REPORT-PAGE-LIMIT
           RAISE EXCEPTION EC-SIZE-OVERFLOW
           RAISE EXCEPTION EC-SORT-MERGE-RELEASE
           RAISE EXCEPTION EC-STORAGE-NOT-AVAIL
           RAISE EXCEPTION EC-USER-SUITE
           RAISE EXCEPTION EC-VALIDATE-FORMAT
           STOP RUN.
