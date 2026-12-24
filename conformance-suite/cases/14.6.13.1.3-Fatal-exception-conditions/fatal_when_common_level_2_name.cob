      *>--- conformance-case
      *> id: fatal_when_common_level_2_name
      *> rules: [GR-14.6.13.1.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.3 4): "If the executed statement is within
      *> imperative-statement-1 of a PERFORM statement that contains a
      *> WHEN phrase that specifies the exception-name associated with
      *> the exception condition or an exception-name of a higher level
      *> in the same hierarchy, the imperative statement in the WHEN
      *> phrase is executed. If WHEN COMMON is specified, the
      *> imperative-statement within the COMMON phrase is executed.
      *> Execution of the last imperative statement is terminated
      *> abnormally". The WHEN phrase names the level-2 name EC-RANGE
      *> and WHEN COMMON is specified: both statements run and the run
      *> unit ends.
      *> Fails if the level-2 name does not select the condition (no
      *> WHEN line), if the COMMON phrase is not executed, or if the
      *> run unit goes on after it (NOT INTERRUPTED or NOT TERMINATED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FATWHEN2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D1-P.
           DISPLAY "USE NOT SELECTED".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM
               DISPLAY "BEFORE"
               RAISE EXCEPTION EC-RANGE-INDEX
               DISPLAY "NOT INTERRUPTED"
           WHEN EC-SIZE
               DISPLAY "OTHER HIERARCHY"
           WHEN EC-RANGE
               DISPLAY "WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           WHEN COMMON
               DISPLAY "COMMON"
           END-PERFORM
           DISPLAY "NOT TERMINATED"
           STOP RUN.
