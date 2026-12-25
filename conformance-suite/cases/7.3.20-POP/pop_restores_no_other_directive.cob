      *>--- conformance-case
      *> id: pop_restores_no_other_directive
      *> rules: [GR-7.3.20.4-1, GR-7.3.20.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR1: with a directive-name "the state of the
      *> compiler directive referenced by the POP directive shall be
      *> restored"; GR3: with ALL "the state of all of the directives
      *> that were previously stored by a PUSH directive". So a
      *> directive that the POP does not name, or that no PUSH stored,
      *> keeps its state.
      *> EC-OVERFLOW-STRING is not fatal, and its declarative displays
      *> CHECKED: each STRING statement overflows and shows whether the
      *> checking is on. Before each leg V is 1 and the checking is off;
      *> the leg defines V again and turns the checking on.
      *> 1: DEFINE and TURN are saved each by its own PUSH. POP DEFINE
      *> restores V alone, and POP TURN then turns the checking off.
      *> 2: PUSH ALL saves both; the same follows.
      *> 3: TURN alone is saved. POP ALL turns the checking off, and V
      *> stays 4.
      *> Fails if a POP by name restores the whole of what was saved, or
      *> if POP ALL takes a directive that no PUSH stored back to an
      *> earlier state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103POP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-D PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-P.
           DISPLAY "CHECKED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
       >>DEFINE V AS 1
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
       >>PUSH DEFINE
       >>PUSH TURN
       >>DEFINE V AS 2 OVERRIDE
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>POP DEFINE
       >>IF V = 1
           DISPLAY "1 V RESTORED"
       >>ELSE
           DISPLAY "1 V LOST"
       >>END-IF
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
       >>POP TURN
           DISPLAY "1 OFF AGAIN"
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
       >>PUSH ALL
       >>DEFINE V AS 3 OVERRIDE
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>POP DEFINE
       >>IF V = 1
           DISPLAY "2 V RESTORED"
       >>ELSE
           DISPLAY "2 V LOST"
       >>END-IF
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
       >>POP TURN
           DISPLAY "2 OFF AGAIN"
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
       >>PUSH TURN
       >>DEFINE V AS 4 OVERRIDE
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           DISPLAY "3 ON"
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
       >>POP ALL
       >>IF V = 4
           DISPLAY "3 V STAYS"
       >>ELSE
           DISPLAY "3 V CHANGED"
       >>END-IF
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-D
           DISPLAY "END"
           STOP RUN.
