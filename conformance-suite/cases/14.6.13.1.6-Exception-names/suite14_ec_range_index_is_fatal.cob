      *>--- conformance-case
      *> id: suite14_ec_range_index_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.109, 2014-GR-14.6.12.1.5-T14.84,
      *>    2002-GR-14.5.12.1.5-T14.73]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 84: "EC-RANGE-INDEX | Fatal |
      *> Index set outside"
      *> §2014:14.6.12.1.2 GR2: "If execution of the declarative
      *> completes normally the execution of the run unit is terminated
      *> abnormally"
      *> EC-RANGE-INDEX is a fatal exception condition: its declarative
      *> runs, and because that declarative completes normally the run
      *> unit is terminated abnormally, so the statement after RAISE is
      *> not executed. A compiler that gives the condition the nonfatal
      *> category, or does not know the name, prints AFTER or nothing.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15FNXY1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-RANGE-INDEX.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "AFTER"
           STOP RUN.
