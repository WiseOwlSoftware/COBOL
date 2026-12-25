      *>--- conformance-case
      *> id: propagate_on_for_every_unit_that_follows
      *> rules: [2002-GR-7.2.17.3-1, 2002-GR-7.2.17.3-2,
      *>    2002-FMT-7.2.17.1, GR-7.3.21.4-1, 2014-GR-7.3.18.3-1,
      *>    2002-GR-14.8.31.3-2, GR-7.3.25.4-6, 2002-SR-7.2.17.2-1,
      *>    SR-7.3.21.3-1, 2002-SR-10.5.2-6, 2014-SR-10.6.2-5,
      *>    SR-10.6.2-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:7.2.17.3 GR1: "When the ON phrase is specified or
      *> implied, automatic propagation of exception conditions
      *> becomes enabled for functions, methods, and programs that
      *> follow in the compilation group", until OFF or the end of
      *> the group.
      *> PROPAGATE ON stands before a function and a class with a
      *> method, OFF before the main program, ON again before a
      *> program, and after OFF, PROPAGATE alone, which implies ON,
      *> before a last program. Each of the five stores beyond its
      *> table: the exception condition EC-BOUND-SUBSCRIPT, whose
      *> checking is on, is fatal, and none has a declarative. So
      *> it goes to the activating statement as by GOBACK RAISING
      *> LAST (§2002:7.2.17.3 GR2), and the declarative of the main
      *> program shows its name and resumes at the next statement.
      *> The class has a second method, invoked inline: the statement
      *> that holds the inline invocation is the activating one, and
      *> the resumption is after it (§2002:14.8.31.3 GR2 b).
      *> Fails if a unit runs on after its error, or if the run
      *> unit ends in one of them.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PROPFUN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       LINKAGE SECTION.
       01  L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-PARA.
           MOVE "A" TO T-E(T-I)
           DISPLAY "FUNCTION AFTER THE ERROR"
           GOBACK.
       END FUNCTION PROPFUN.
       IDENTIFICATION DIVISION.
       CLASS-ID. PROPCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PROPMET.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO T-E(T-I)
           DISPLAY "METHOD AFTER THE ERROR"
           GOBACK.
       END METHOD PROPMET.
       IDENTIFICATION DIVISION.
       METHOD-ID. PROPVAL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       LINKAGE SECTION.
       01  L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-PARA.
           MOVE "A" TO T-E(T-I)
           DISPLAY "INLINE METHOD AFTER THE ERROR"
           GOBACK.
       END METHOD PROPVAL.
       END FACTORY.
       END CLASS PROPCLS.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PROPFUN
           CLASS PROPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "-".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CATCH SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       CATCH-PARA.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "PROPPGM"
           DISPLAY "AFTER THE PROGRAM"
           MOVE PROPFUN () TO R
           DISPLAY "AFTER THE FUNCTION"
           INVOKE PROPCLS "PROPMET"
           DISPLAY "AFTER THE METHOD"
           MOVE PROPCLS :: "PROPVAL" TO R
           DISPLAY "AFTER THE INLINE INVOCATION"
           CALL "PROPLST"
           DISPLAY "AFTER THE LAST PROGRAM"
           STOP RUN.
       END PROGRAM PROPALL.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPPGM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO T-E(T-I)
           DISPLAY "PROGRAM AFTER THE ERROR"
           GOBACK.
       END PROGRAM PROPPGM.
       >>PROPAGATE OFF
       >>PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPLST.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO T-E(T-I)
           DISPLAY "LAST PROGRAM AFTER THE ERROR"
           GOBACK.
       END PROGRAM PROPLST.
