      *>--- conformance-case
      *> id: suite14_ec_report_varying_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.127, 2014-GR-14.6.12.1.5-T14.102,
      *>    2002-GR-14.5.12.1.5-T14.91]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 102: "EC-REPORT-VARYING | Fatal
      *> | VARYING clause expression noninteger"
      *> §2014:14.6.12.1.2 GR2: "If execution of the declarative
      *> completes normally the execution of the run unit is terminated
      *> abnormally"
      *> EC-REPORT-VARYING is a fatal exception condition: its
      *> declarative runs, and because that declarative completes
      *> normally the run unit is terminated abnormally, so the
      *> statement after RAISE is not executed. A compiler that gives
      *> the condition the nonfatal category, or does not know the name,
      *> prints AFTER or nothing.
       >>TURN EC-REPORT-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1FK79YF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-REPORT-VARYING.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-REPORT-VARYING
           DISPLAY "AFTER"
           STOP RUN.
