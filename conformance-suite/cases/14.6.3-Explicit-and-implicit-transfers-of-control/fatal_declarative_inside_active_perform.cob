      *>--- conformance-case
      *> id: fatal_declarative_inside_active_perform
      *> rules: [GR-14.6.3-p8]
      *> accept: {from: 2023}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.3: "In the declarative section for a fatal
      *> exception condition, there is no next executable statement
      *> after either the last statement when the paragraph in which it
      *> appears is not being executed under the control of some other
      *> COBOL statement, or the last statement when the statement is
      *> in the range of an active PERFORM statement executed in a
      *> different section and this last statement of the declarative
      *> section is not also the last statement of the procedure that
      *> is the exit of the active PERFORM statement. In these cases
      *> ... the run unit is terminated abnormally". The second case.
      *> RAISE runs the declarative while a PERFORM statement of the
      *> section MAIN is active, whose exit is the paragraph WORK-2 and
      *> not the last statement of the declarative: after LAST
      *> STATEMENT the run unit ends.
      *> Fails if control goes back to the active PERFORM statement
      *> (AFTER PERFORM) or into its range (NOT TERMINATED).
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONEXT2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D1-A.
           DISPLAY "DECLARATIVE".
       D1-B.
           DISPLAY "LAST STATEMENT".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       D2-A.
           DISPLAY "NEXT SECTION".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM WORK-1 THRU WORK-2
           DISPLAY "AFTER PERFORM"
           STOP RUN.
       WORK-1.
           DISPLAY "WORK"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED".
       WORK-2.
           DISPLAY "NOT TERMINATED 2".
