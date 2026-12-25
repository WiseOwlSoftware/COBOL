      *>--- conformance-case
      *> id: propagate_off_for_a_function
      *> rules: [2002-GR-7.2.17.3-3, 2014-GR-7.3.18.3-3, GR-7.3.21.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:7.2.17.3 GR3 (§2014:7.3.18.3, §2023:7.3.21.4): "When the
      *> OFF phrase is specified, automatic propagation of exception
      *> conditions becomes disabled for functions, methods, and programs
      *> that follow in the compilation group until a PROPAGATE directive
      *> specifying the ON phrase is encountered."
      *> The first function follows ON, the second OFF. Each stores
      *> beyond its table: the exception condition EC-BOUND-SUBSCRIPT,
      *> whose checking is on, is fatal, and neither has a declarative.
      *> The first goes to the MOVE statement of the main program, whose
      *> declarative shows CAUGHT and resumes. The second is not
      *> propagated: "execution of the run unit is terminated abnormally"
      *> (§2002:14.5.12.1.2, §2014:14.6.12.1.2, §2023:14.6.13.1.3).
      *> Fails if the condition of the second is propagated too: a second
      *> CAUGHT, and the line after it.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. POFFUN1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       LINKAGE SECTION.
       01  L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-PARA.
           DISPLAY "FIRST"
           MOVE "A" TO T-E(T-I)
           DISPLAY "WRONG, AFTER THE ERROR"
           GOBACK.
       END FUNCTION POFFUN1.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       FUNCTION-ID. POFFUN2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       LINKAGE SECTION.
       01  L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-PARA.
           DISPLAY "SECOND"
           MOVE "A" TO T-E(T-I)
           DISPLAY "WRONG, AFTER THE ERROR"
           GOBACK.
       END FUNCTION POFFUN2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POFFUNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION POFFUN1
           FUNCTION POFFUN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X VALUE "-".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CATCH-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       CATCH-P.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE POFFUN1 () TO R
           DISPLAY "AFTER THE FIRST"
           MOVE POFFUN2 () TO R
           DISPLAY "WRONG, AFTER THE SECOND"
           STOP RUN.
       END PROGRAM POFFUNM.
