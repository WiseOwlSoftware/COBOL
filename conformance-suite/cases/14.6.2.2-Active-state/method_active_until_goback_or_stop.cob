      *>--- conformance-case
      *> id: method_active_until_goback_or_stop
      *> rules: [GR-14.6.2.2-p3, 2014-GR-14.6.2.1.1-p3,
      *>    2002-GR-14.5.2.1.1-p3, 2002-GR-14.5.2.1-p1,
      *>    2014-GR-14.6.2.1-p1, GR-14.6.2.1-p1, 2002-GR-14.5.2.1.1-p1,
      *>    2014-GR-14.6.2.1.1-p1, GR-14.6.2.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.2: "An instance of a method is placed in an
      *> active state when it is successfully activated and remains
      *> active until the execution of a GOBACK or STOP statement
      *> within this instance of this method." The method GO-DOWN
      *> invokes itself. Each instance keeps its own D while the inner
      *> ones run and end, goes on after them, and ends at its own
      *> GOBACK: the statement after GOBACK never runs. The second
      *> invocation executes STOP in its inner instance, and no
      *> instance goes on.
      *> Fails if the GOBACK of an inner instance ends the outer ones
      *> (STILL lines are missing), if the instances share one state
      *> (STILL shows the inner D) or if STOP ends one instance only
      *> (STILL or NOT STOPPED prints after STOPPING).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACTCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GO-DOWN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  D       PIC X VALUE "?".
       LINKAGE SECTION.
       01  DEPTH   PIC X.
       01  HOW     PIC X(4).
       PROCEDURE DIVISION USING DEPTH HOW.
       P1.
           MOVE DEPTH TO D
           DISPLAY "ENTER " D
           EVALUATE D
               WHEN "1"
                   INVOKE SELF "GO-DOWN" USING BY CONTENT "2" HOW
                   DISPLAY "STILL " D
               WHEN "2"
                   INVOKE SELF "GO-DOWN" USING BY CONTENT "3" HOW
                   DISPLAY "STILL " D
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
       END METHOD GO-DOWN.
       END OBJECT.
       END CLASS ACTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE ACTCLS.
       PROCEDURE DIVISION.
       P1.
           INVOKE ACTCLS "NEW" RETURNING O
           INVOKE O "GO-DOWN" USING BY CONTENT "1" "BACK"
           DISPLAY "BACK"
           INVOKE O "GO-DOWN" USING BY CONTENT "2" "STOP"
           DISPLAY "NOT STOPPED"
           STOP RUN.
       END PROGRAM ACTMP.
