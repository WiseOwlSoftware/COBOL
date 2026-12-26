      *>--- conformance-case
      *> id: turn_ec_all_every_family
      *> rules: [GR-7.3.25.4-2, 2002-GR-7.2.19.3-2,
      *>    2014-GR-7.3.20.3-2, 2014-GR-14.6.12.1.2-2,
      *>    2002-GR-14.5.12.1.5-T14.1, 2014-GR-14.6.12.1.5-T14.1,
      *>    GR-14.6.13.1.6-T13.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.4 GR2 (§2014:7.3.20.3 GR2, §2002:7.2.19.3 GR2):
      *> EC-ALL has the effect of a TURN directive that names every
      *> exception-name. A statement prints its exception-name only
      *> when the TURN enabled the check, for no conditional phrase is
      *> written that would enable it by itself (§2023:14.7.5).
      *> Each line is of another level-2 name: EC-OVERFLOW, EC-BOUND,
      *> EC-SIZE and EC-USER.
      *> Fails if EC-ALL enables fewer of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNALLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 VALUE "z".
       01 I PIC 9 VALUE 5.
       01 N PIC 9 VALUE 9.
       01 D PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS (1:18).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
       >>TURN EC-ALL CHECKING ON
           STRING "ABC" DELIMITED BY SIZE INTO D.
           MOVE E (I) TO D.
           ADD 5 TO N.
           RAISE EXCEPTION EC-USER-X.
           STOP RUN.
