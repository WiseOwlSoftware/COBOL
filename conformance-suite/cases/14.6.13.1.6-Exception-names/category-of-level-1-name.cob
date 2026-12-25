      *>--- conformance-case
      *> id: category-of-level-1-name
      *> rules: [GR-14.6.13.1.6-p3, 2014-GR-14.6.12.1.5-p3,
      *>    2002-GR-14.5.12.1.5-p3, 2002-GR-14.5.12.1.2-2,
      *>    GR-14.6.13.1.3-5, GR-14.6.13.1.4-3, 2014-GR-14.6.12.1.3-2,
      *>    2002-GR-14.5.12.1.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, the same at §2014:14.6.12.1.5: "The
      *> category of a level-1 or level-2 exception condition is that
      *> of the level-3 exception condition that was raised." The
      *> declarative names the level-1 name EC-ALL. EC-RANGE-INVALID is
      *> nonfatal: the declarative completes and the statement after
      *> RAISE runs (§2023:14.6.13.1.4). EC-RANGE-INDEX is fatal: the
      *> same declarative completes and the run unit ends
      *> (§2023:14.6.13.1.3).
      *> Fails if EC-ALL has one category of its own: as fatal, GOES ON
      *> is missing; as nonfatal, NOT ENDED prints.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13L1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D1-P.
           DISPLAY "DECLARATIVE " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-RANGE-INVALID
           DISPLAY "GOES ON"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT ENDED"
           STOP RUN.
