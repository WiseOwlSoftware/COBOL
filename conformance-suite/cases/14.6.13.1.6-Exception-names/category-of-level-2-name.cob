      *>--- conformance-case
      *> id: category-of-level-2-name
      *> rules: [GR-14.6.13.1.6-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6: "The category of a level-1 or level-2
      *> exception condition is that of the level-3 exception condition
      *> that was raised." The declarative names the level-2 name
      *> EC-RANGE. EC-RANGE-INVALID is nonfatal: the declarative
      *> completes and the statement after RAISE runs (14.6.13.1.4).
      *> EC-RANGE-INDEX is fatal: the same declarative completes and
      *> the run unit ends (14.6.13.1.3).
      *> Fails if EC-RANGE has one category of its own: as fatal,
      *> GOES ON is missing; as nonfatal, NOT ENDED prints.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13L2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE.
       D1-P.
           DISPLAY "DECLARATIVE "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-RANGE-INVALID
           DISPLAY "GOES ON"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT ENDED"
           STOP RUN.
