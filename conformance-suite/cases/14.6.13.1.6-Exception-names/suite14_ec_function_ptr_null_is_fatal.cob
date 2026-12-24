      *>--- conformance-case
      *> id: suite14_ec_function_ptr_null_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.47, 2014-GR-14.6.12.1.5-T14.33]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 33: "EC-FUNCTION-PTR-NULL |
      *> Fatal | Function pointer used in calling"
      *> §2014:14.6.12.1.2 GR2: "If execution of the declarative
      *> completes normally the execution of the run unit is terminated
      *> abnormally"
      *> EC-FUNCTION-PTR-NULL is a fatal exception condition: its
      *> declarative runs, and because that declarative completes
      *> normally the run unit is terminated abnormally, so the
      *> statement after RAISE is not executed. A compiler that gives
      *> the condition the nonfatal category, or does not know the name,
      *> prints AFTER or nothing.
       >>TURN EC-FUNCTION-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1B8F71M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-FUNCTION-PTR-NULL.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-FUNCTION-PTR-NULL
           DISPLAY "AFTER"
           STOP RUN.
