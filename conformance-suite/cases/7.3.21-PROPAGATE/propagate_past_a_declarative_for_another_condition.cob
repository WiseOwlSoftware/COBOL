      *>--- conformance-case
      *> id: propagate_past_a_declarative_for_another_condition
      *> rules: [GR-7.3.21.4-2, 2014-GR-7.3.18.3-2,
      *>    2002-GR-7.2.17.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:7.2.17.3 GR2, the same in §2014:7.3.18.3 GR2: under
      *> PROPAGATE ON "any exception condition raised and not handled
      *> by either an exception phrase or a declarative in that runtime
      *> element shall be propagated as though a GOBACK RAISING LAST
      *> statement were executed in a declarative for that exception
      *> condition". §2023:7.3.21.4 GR2 says "exception processing
      *> procedures" where the older texts say "a declarative".
      *> PRPOTHB, under PROPAGATE ON, has a declarative for
      *> EC-OVERFLOW-STRING and none for EC-SIZE-ZERO-DIVIDE. The
      *> checking of both is on. Its STRING statement overflows and the
      *> declarative handles that condition (OWN DECLARATIVE, STRING
      *> HANDLED). Then it divides by zero without a SIZE ERROR phrase:
      *> no declarative of PRPOTHB is for that condition, so it is
      *> propagated to the CALL statement, where the declarative of
      *> PRPOTHA runs (CAUGHT) and resumes after the CALL statement.
      *> Fails if an element that has a declarative propagates nothing
      *> and the run unit ends in it (no CAUGHT line), if its
      *> declarative serves a condition that it does not name (OWN
      *> DECLARATIVE twice, DIVIDE CONTINUED), or if the condition
      *> that is handled is propagated too (CAUGHT EC-OVERFLOW-STRING).
       >>TURN EC-SIZE-ZERO-DIVIDE EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRPOTHA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ALL-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       ALL-P.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "PRPOTHB"
           DISPLAY "AFTER THE CALL"
           STOP RUN.
       END PROGRAM PRPOTHA.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRPOTHB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC 9 VALUE 0.
       01  Q PIC 9 VALUE 0.
       01  T PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       STR-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       STR-P.
           DISPLAY "OWN DECLARATIVE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           STRING "ABC" DELIMITED BY SIZE INTO T
           DISPLAY "STRING HANDLED"
           DIVIDE Z INTO 5 GIVING Q
           DISPLAY "DIVIDE CONTINUED"
           GOBACK.
       END PROGRAM PRPOTHB.
