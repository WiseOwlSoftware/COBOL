      *>--- conformance-case
      *> id: suite14_ec_range_search_index_is_nonfatal
      *> rules: [GR-14.6.13.1.6-T13.114, 2014-GR-14.6.12.1.5-T14.89,
      *>    2002-GR-14.5.12.1.5-T14.78]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 89: "EC-RANGE-SEARCH-INDEX | NF
      *> | No table element found in SEARCH"
      *> §2014:14.6.12.1.3 GR2: "If execution of the declarative
      *> completes normally, execution continues as specified in the
      *> statement for normal execution."
      *> EC-RANGE-SEARCH-INDEX is a nonfatal exception condition: its
      *> declarative runs, completes normally, and execution continues
      *> with the statement after RAISE. A compiler that gives the
      *> condition the fatal category stops before AFTER.
       >>TURN EC-RANGE-SEARCH-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPKSIMZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-RANGE-SEARCH-INDEX.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-SEARCH-INDEX
           DISPLAY "AFTER"
           STOP RUN.
