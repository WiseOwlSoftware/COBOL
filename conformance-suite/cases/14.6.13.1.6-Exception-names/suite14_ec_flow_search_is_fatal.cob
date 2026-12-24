      *>--- conformance-case
      *> id: suite14_ec_flow_search_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.40, 2014-GR-14.6.12.1.5-T14.28]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 28: "EC-FLOW-SEARCH | Fatal |
      *> Invalid use of SET"
      *> §2014:14.6.12.1.2 GR2: "If execution of the declarative
      *> completes normally the execution of the run unit is terminated
      *> abnormally"
      *> EC-FLOW-SEARCH is a fatal exception condition: its declarative
      *> runs, and because that declarative completes normally the run
      *> unit is terminated abnormally, so the statement after RAISE is
      *> not executed. A compiler that gives the condition the nonfatal
      *> category, or does not know the name, prints AFTER or nothing.
       >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W86AKWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-FLOW-SEARCH.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-FLOW-SEARCH
           DISPLAY "AFTER"
           STOP RUN.
