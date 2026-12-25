      *>--- conformance-case
      *> id: fatal_declarative_has_no_next_statement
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
      *> ... the run unit is terminated abnormally". The first case.
      *> PERFORM D1-B first executes the last paragraph under the
      *> control of a PERFORM statement, so control goes back to that
      *> statement. Then RAISE runs the declarative of a fatal
      *> condition: after LAST STATEMENT the run unit ends.
      *> Fails if control goes on to the next section (NEXT SECTION),
      *> to the statement after RAISE or to the END DECLARATIVES (NOT
      *> TERMINATED).
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONEXT1.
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
           PERFORM D1-B
           DISPLAY "BACK FROM PERFORM"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
