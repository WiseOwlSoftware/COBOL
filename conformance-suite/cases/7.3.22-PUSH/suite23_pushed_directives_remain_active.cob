      *>--- conformance-case
      *> id: suite23_pushed_directives_remain_active
      *> rules: [GR-7.3.22.4-3, GR-7.3.20.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.4 GR3: "The effects of the directive being pushed
      *> remain active." Between a PUSH and the POP, nothing sets the
      *> pushed directives again.
      *> CHECKED comes from the USE procedure: §2023:14.6.13.1.4 runs it
      *> for a nonfatal exception when checking is on, so TURN stays in
      *> force after PUSH TURN and after PUSH ALL. The two compilation
      *> variables keep their values after PUSH ALL, and POP ALL gives
      *> both their values back. The last lines are free form after PUSH
      *> SOURCE.
      *> Fails if a PUSH puts a directive back to its default state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PUSHKEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-P.
           DISPLAY "CHECKED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
       >>DEFINE V1 AS 1
       >>DEFINE V2 AS 2
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       >>PUSH TURN
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "AFTER PUSH TURN"
       >>PUSH ALL
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "AFTER PUSH ALL"
       >>IF V1 = 1 AND V2 = 2
           DISPLAY "V1 V2 STAND"
       >>ELSE
           DISPLAY "V1 V2 LOST"
       >>END-IF
       >>DEFINE V1 AS 3 OVERRIDE
       >>DEFINE V2 AS 4 OVERRIDE
       >>POP ALL
       >>IF V1 = 1 AND V2 = 2
           DISPLAY "BOTH RESTORED"
       >>ELSE
           DISPLAY "NOT BOTH"
       >>END-IF
       >>SOURCE FORMAT IS FREE
>>PUSH SOURCE
DISPLAY "STILL FREE"
STOP RUN.
