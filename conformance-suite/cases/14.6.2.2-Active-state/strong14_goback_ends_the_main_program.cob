      *>--- conformance-case
      *> id: strong14_goback_ends_the_main_program
      *> rules: [GR-14.6.2.2-p4, 2014-GR-14.6.2.1.1-p4,
      *>    2002-GR-14.5.2.1.1-p4, GR-14.6.3-p7, 2014-GR-14.6.3-p7,
      *>    2002-GR-14.5.3-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.2 p4: an instance of a program remains active
      *> until "a GOBACK statement within either that same called
      *> program or a program that is not under the control of a
      *> calling runtime element". §2023:14.6.3 p7: "There is no next
      *> executable statement when the execution of" a GOBACK transfers
      *> control outside the source element. The GOBACK of S14GBS ends
      *> S14GBS alone (AFTER THE CALL prints); the GOBACK of S14GBM
      *> ends the run unit. If GOBACK were a CONTINUE, or returned to
      *> the next paragraph, a NOT REACHED line would print.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GBM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           CALL "S14GBS"
           DISPLAY "AFTER THE CALL"
           PERFORM LEAVE-P
           DISPLAY "NOT REACHED 1".
       NEXT-P.
           DISPLAY "NOT REACHED 2".
       LEAVE-P.
           DISPLAY "LEAVE"
           GOBACK.
       LAST-P.
           DISPLAY "NOT REACHED 3".
       END PROGRAM S14GBM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GBS.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "SUB"
           PERFORM LEAVE-P
           DISPLAY "NOT REACHED 4".
       LEAVE-P.
           GOBACK.
       LAST-P.
           DISPLAY "NOT REACHED 5".
       END PROGRAM S14GBS.
