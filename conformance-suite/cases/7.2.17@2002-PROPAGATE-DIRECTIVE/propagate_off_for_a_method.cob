      *>--- conformance-case
      *> id: propagate_off_for_a_method
      *> rules: [2002-GR-7.2.17.3-3, 2014-GR-7.3.18.3-3, GR-7.3.21.4-3, 2002-GR-14.5.12.1.2-3, 2014-GR-14.6.12.1.2-3, GR-14.6.13.1.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:7.2.17.3 GR3 (§2014:7.3.18.3, §2023:7.3.21.4): "When the
      *> OFF phrase is specified, automatic propagation of exception
      *> conditions becomes disabled for functions, methods, and programs
      *> that follow in the compilation group until a PROPAGATE directive
      *> specifying the ON phrase is encountered."
      *> The first method follows ON, the second OFF. Each stores beyond
      *> its table: the exception condition EC-BOUND-SUBSCRIPT, whose
      *> checking is on, is fatal, and neither has a declarative. The
      *> first goes to the INVOKE statement of the main program, whose
      *> declarative shows CAUGHT and resumes. The second is not
      *> propagated: "execution of the run unit is terminated abnormally"
      *> (§2002:14.5.12.1.2, §2014:14.6.12.1.2, §2023:14.6.13.1.3).
      *> Fails if the condition of the second is propagated too: a second
      *> CAUGHT, and the line after it.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       CLASS-ID. POFCLS1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. POFMET1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIRST"
           MOVE "A" TO T-E(T-I)
           DISPLAY "WRONG, AFTER THE ERROR"
           GOBACK.
       END METHOD POFMET1.
       END FACTORY.
       END CLASS POFCLS1.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. POFCLS2.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. POFMET2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T-I PIC 9 VALUE 4.
       01  T.
           05  T-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SECOND"
           MOVE "A" TO T-E(T-I)
           DISPLAY "WRONG, AFTER THE ERROR"
           GOBACK.
       END METHOD POFMET2.
       END FACTORY.
       END CLASS POFCLS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POFMETM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS POFCLS1
           CLASS POFCLS2.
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
           INVOKE POFCLS1 "POFMET1"
           DISPLAY "AFTER THE FIRST"
           INVOKE POFCLS2 "POFMET2"
           DISPLAY "WRONG, AFTER THE SECOND"
           STOP RUN.
       END PROGRAM POFMETM.
