      *>--- conformance-case
      *> id: strong14_level_2_name_has_the_category_of_its_condition
      *> rules: [2014-GR-14.6.12.1.5-p3, 2002-GR-14.5.12.1.5-p3,
      *>    GR-14.6.13.1.6-p3, 2002-GR-14.5.12.1-p9,
      *>    2014-GR-14.6.12.1-p9, GR-14.6.13.1.1-p10]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5, column Cat: "The category of a level-1 or
      *> level-2 exception condition is that of the level-3 exception
      *> condition that was raised." One USE names the level-2 EC-DATA.
      *> EC-DATA-CONVERSION is nonfatal (NF): after the procedure the
      *> statement that follows the RAISE runs. EC-DATA-PTR-NULL is
      *> fatal: the run unit ends after the same procedure. If EC-DATA
      *> had one category of its own, AFTER CONVERSION would be missing
      *> or AFTER PTR-NULL would print.
       >>TURN EC-DATA CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CAT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA.
       D-P.
           DISPLAY "USE EC-DATA " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-DATA-CONVERSION
           DISPLAY "AFTER CONVERSION"
           RAISE EXCEPTION EC-DATA-PTR-NULL
           DISPLAY "AFTER PTR-NULL"
           STOP RUN.
