      *>--- conformance-case
      *> id: table14-fatal-2014
      *> rules: [2014-GR-14.6.12.1.5-T14.13,
      *>    2014-GR-14.6.12.1.5-T14.18, 2014-GR-14.6.12.1.5-T14.19,
      *>    2014-GR-14.6.12.1.5-T14.28, 2014-GR-14.6.12.1.5-T14.31,
      *>    2014-GR-14.6.12.1.5-T14.32, 2014-GR-14.6.12.1.5-T14.33,
      *>    2014-GR-14.6.12.1.5-T14.55]
      *> accept: [2014]
      *> requires: [A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> Table 14 of §2014:14.6.12.1.5, names the 2014 text adds: they
      *> stand there with the category Fatal. Each is raised in a unit
      *> under PROPAGATE ON that has no declarative: a fatal condition
      *> is propagated as by GOBACK RAISING LAST EXCEPTION
      *> (§2014:14.6.12.1.2 rule 3) and the USE procedure of its level-2
      *> name in the caller prints it.
      *> Fails if a name is unknown, stands under another level-2 name
      *> (another word is printed) or is nonfatal: the raising unit
      *> then goes on and prints NOT FATAL (§2014:14.6.12.1.3 rule 3).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       D1-P.
           DISPLAY "BOUND "
               FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA.
       D2-P.
           DISPLAY "DATA "
               FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       D3-P.
           DISPLAY "FLOW "
               FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D4 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION.
       D4-P.
           DISPLAY "FUNCTION "
               FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D5 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D5-P.
           DISPLAY "OO "
               FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM 8 TIMES
               ADD 1 TO N
               CALL "T14FNS" USING N
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM T14FN.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14FNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
       M1.
           EVALUATE N
           WHEN 1
               RAISE EXCEPTION EC-BOUND-TABLE-LIMIT
           WHEN 2
               RAISE EXCEPTION EC-DATA-NOT-FINITE
           WHEN 3
               RAISE EXCEPTION EC-DATA-OVERFLOW
           WHEN 4
               RAISE EXCEPTION EC-FLOW-SEARCH
           WHEN 5
               RAISE EXCEPTION EC-FUNCTION-NOT-FOUND
           WHEN 6
               RAISE EXCEPTION EC-FUNCTION-PTR-INVALID
           WHEN 7
               RAISE EXCEPTION EC-FUNCTION-PTR-NULL
           WHEN 8
               RAISE EXCEPTION EC-OO-ARG-OMITTED
           END-EVALUATE.
           DISPLAY "NOT FATAL".
           GOBACK.
       END PROGRAM T14FNS.
