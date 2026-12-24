      *>--- conformance-case
      *> id: suite14_ec_function_ptr_invalid_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.46, 2014-GR-14.6.12.1.5-T14.32]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 32: "EC-FUNCTION-PTR-INVALID |
      *> Fatal | Signature mismatch"
      *> §2014:14.6.12.1.2 GR2: "If execution of the declarative
      *> completes normally the execution of the run unit is terminated
      *> abnormally"
      *> EC-FUNCTION-PTR-INVALID is a fatal exception condition: its
      *> declarative runs, and because that declarative completes
      *> normally the run unit is terminated abnormally, so the
      *> statement after RAISE is not executed. A compiler that gives
      *> the condition the nonfatal category, or does not know the name,
      *> prints AFTER or nothing.
       >>TURN EC-FUNCTION-PTR-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHN8P1S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-FUNCTION-PTR-INVALID.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-FUNCTION-PTR-INVALID
           DISPLAY "AFTER"
           STOP RUN.
