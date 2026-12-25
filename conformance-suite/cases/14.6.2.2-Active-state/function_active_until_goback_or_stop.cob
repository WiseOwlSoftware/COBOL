      *>--- conformance-case
      *> id: function_active_until_goback_or_stop
      *> rules: [GR-14.6.2.2-p2, 2014-GR-14.6.2.1.1-p2,
      *>    2002-GR-14.5.2.1.1-p2, 2002-GR-14.5.2.1-p1,
      *>    2014-GR-14.6.2.1-p1, GR-14.6.2.1-p1, 2002-GR-14.5.2.1.1-p1,
      *>    2014-GR-14.6.2.1.1-p1, GR-14.6.2.2-p1, 2002-SR-8.4.5.5-p1,
      *>    SR-8.4.6.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.2: "An instance of a function is placed in an
      *> active state when it is successfully activated and remains
      *> active until the execution of a GOBACK or STOP statement
      *> within this instance of this function." ACTF activates itself.
      *> Each instance keeps its own D while the inner ones run and
      *> end, goes on after them, and ends at its own GOBACK: the
      *> statement after GOBACK never runs. The second activation
      *> executes STOP in its inner instance, and no instance goes on.
      *> Fails if the GOBACK of an inner instance ends the outer ones
      *> (STILL lines are missing), if the instances share one state
      *> (STILL shows the inner D) or if STOP ends one instance only
      *> (STILL or NOT STOPPED prints after STOPPING).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ACTF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  D       PIC X VALUE "?".
       01  X       PIC X VALUE "?".
       LINKAGE SECTION.
       01  DEPTH   PIC X.
       01  HOW     PIC X(4).
       01  R       PIC X.
       PROCEDURE DIVISION USING DEPTH HOW RETURNING R.
       P1.
           MOVE DEPTH TO D
           MOVE D TO R
           DISPLAY "ENTER " D
           EVALUATE D
               WHEN "1"
                   MOVE FUNCTION ACTF("2" HOW) TO X
                   DISPLAY "STILL " D " AFTER " X
               WHEN "2"
                   MOVE FUNCTION ACTF("3" HOW) TO X
                   DISPLAY "STILL " D " AFTER " X
               WHEN "3"
                   IF HOW = "STOP"
                       DISPLAY "STOPPING"
                       STOP RUN
                   END-IF
           END-EVALUATE
           PERFORM LEAVE-P
           DISPLAY "NOT ENDED".
       LEAVE-P.
           DISPLAY "LEAVE " D
           GOBACK.
       END FUNCTION ACTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ACTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W       PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION ACTF("1" "BACK") TO W
           DISPLAY "BACK " W
           MOVE FUNCTION ACTF("2" "STOP") TO W
           DISPLAY "NOT STOPPED"
           STOP RUN.
       END PROGRAM ACTFP.
