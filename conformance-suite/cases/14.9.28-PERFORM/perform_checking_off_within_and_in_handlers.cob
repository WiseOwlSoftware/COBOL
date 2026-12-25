      *>--- conformance-case
      *> id: perform_checking_off_within_and_in_handlers
      *> rules: [GR-14.9.28.4-14, GR-14.9.28.4-20]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR14. "Within imperative-statement-1 any
      *> TURN directive that turns off checking for an exception that
      *> is specified in a WHEN phrase will prevent that WHEN phrase
      *> from being invoked": leg 1 goes on after its RAISE
      *> statement. "An implicit PUSH ALL followed by TURN OFF ALL is
      *> assumed at the end of imperative-statement-1. Immediately
      *> preceding the END PERFORM phrase, there is an implicit POP
      *> ALL": checking for EC-OVERFLOW-STRING, on since the start of
      *> the source, is off in the WHEN phrase of leg 2, where the
      *> STRING statement that overflows runs no USE procedure, and
      *> on again after END-PERFORM, where it runs one. The condition
      *> is not fatal.
      *> The last leg: a WHEN phrase names EC-OVERFLOW-STRING itself.
      *> The implicit TURN directive with OFF at the end is for the
      *> conditions "that were implicitly turned on before the first
      *> statement in imperative-statement-1". Checking for this one
      *> was on, so it stays on (GR22), and the STRING statement after
      *> END-PERFORM runs the USE procedure.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFTRNOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X2 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-1-P.
           DISPLAY "USE EC-OVERFLOW-STRING".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM
       >>TURN EC-USER-A CHECKING OFF
               RAISE EXCEPTION EC-USER-A
               DISPLAY "1 GOES ON"
           WHEN EC-USER-A
               DISPLAY "1 WHEN: WRONG"
           END-PERFORM
           PERFORM
               RAISE EXCEPTION EC-USER-C
           WHEN EC-USER-C
               DISPLAY "2 WHEN"
               STRING "ABCD" DELIMITED BY SIZE INTO X2 END-STRING
               DISPLAY "2 WHEN GOES ON"
           END-PERFORM
           DISPLAY "3 AFTER"
           STRING "ABCD" DELIMITED BY SIZE INTO X2 END-STRING
           DISPLAY "4 GOES ON"
           PERFORM
               DISPLAY "5 BODY"
           WHEN EC-OVERFLOW-STRING
               DISPLAY "5 WHEN: WRONG"
           END-PERFORM
           STRING "ABCD" DELIMITED BY SIZE INTO X2 END-STRING
           DISPLAY "6 END"
           STOP RUN.
