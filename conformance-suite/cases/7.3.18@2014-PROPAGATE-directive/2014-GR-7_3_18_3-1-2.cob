      *>--- conformance-case
      *> id: 2014-GR-7_3_18_3-1-2
      *> rules: [2014-GR-7.3.18.3-1, 2014-GR-7.3.18.3-3,
      *>    GR-7.3.21.4-1, GR-7.3.21.4-3, 2002-GR-7.2.17.3-1,
      *>    2002-GR-7.2.17.3-3, FMT-7.3.21.2, 2002-FMT-7.2.17.1,
      *>    2014-FMT-7.3.18.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:7.3.18.3 GR1 (§2002:7.2.17.3, §2023:7.3.21.4): with ON
      *> "specified or implied, automatic propagation of exception
      *> conditions becomes enabled for functions, methods, and
      *> programs that follow in the compilation group"; GR3: with OFF
      *> it "becomes disabled" for those that follow.
      *> PRGB follows a PROPAGATE that implies ON, PRGC one with OFF,
      *> PRGD one with ON. Each stores beyond its table: the fatal
      *> exception condition EC-BOUND-SUBSCRIPT, whose checking is on
      *> and for which none has a declarative.
      *> PRGB and PRGD: the condition goes to the CALL statement of
      *> PRGM, whose declarative shows "M CAUGHT" and resumes.
      *> PRGC: no declarative and no PROPAGATE ON, so "execution of the
      *> run unit is terminated abnormally" (§2002:14.5.12.1.2 4),
      *> §2014:14.6.12.1.2 4), §2023:14.6.13.1.3 7)): no line follows.
      *> PRGA stands before the first PROPAGATE directive, so it is
      *> none of the programs "that follow": its STRING statement
      *> overflows, EC-OVERFLOW-STRING is not fatal, and PRGA goes on.
      *> Fails if "M STRING CAUGHT" is displayed: ON acts on the units
      *> before the directive too.
      *> Fails if OFF does not disable propagation ("M CAUGHT" and
      *> "M AFTER C" follow), or if implied ON does not enable it.
       >>TURN EC-BOUND-SUBSCRIPT EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
           DISPLAY "M CAUGHT".
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
           DISPLAY "M STRING CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
           CALL "PRGA".
           DISPLAY "M AFTER A".
           CALL "PRGB".
           DISPLAY "M AFTER B".
           CALL "PRGD".
           DISPLAY "M AFTER D".
           CALL "PRGC".
           DISPLAY "M AFTER C".
           STOP RUN.
       END PROGRAM PRGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3).
       PROCEDURE DIVISION.
           STRING "ABCDE" DELIMITED BY SIZE INTO S.
           DISPLAY "PRGA CONTINUED".
           GOBACK.
       END PROGRAM PRGA.
       >>PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGB CONTINUED".
           GOBACK.
       END PROGRAM PRGB.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGC CONTINUED".
           GOBACK.
       END PROGRAM PRGC.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGD CONTINUED".
           GOBACK.
       END PROGRAM PRGD.
