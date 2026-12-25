      *>--- conformance-case
      *> id: suite14_exit_program_raising_a_validate_name
      *> rules: [2014-DOC-A.4.13-10, DOC-A.4.14-10]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:A.4.13 item 10 (§2023:A.4.14 item 10): "EC-VALIDATE
      *> exception conditions in the RAISING phrase of the EXIT and
      *> GOBACK statements". S14EPVR ends with EXIT PROGRAM RAISING
      *> EXCEPTION EC-VALIDATE-RELATION, a nonfatal level-3 name:
      *> "an exception condition is raised in the activating runtime
      *> element" (§2014:14.9.13.3 GR3), whose declarative for
      *> EC-VALIDATE displays it, and the program goes on after the
      *> CALL. The first CALL
      *> returns with no RAISING phrase and displays no name. GOBACK
      *> is in suite14_validate_level_3_names_raised.
      *> Fails if EXIT PROGRAM does not take the name, or if the
      *> caller does not receive it.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EPV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST PIC X(31).
       01  HOW PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "RECEIVED " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "N" TO HOW
           CALL "S14EPVR" USING HOW
           DISPLAY "AFTER THE FIRST"
           MOVE "Y" TO HOW
           CALL "S14EPVR" USING HOW
           DISPLAY "AFTER THE SECOND"
           STOP RUN.
       END PROGRAM S14EPV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EPVR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  HOW PIC X.
       PROCEDURE DIVISION USING HOW.
       SUB-P.
           IF HOW = "N"
               EXIT PROGRAM
           END-IF
           EXIT PROGRAM RAISING EXCEPTION EC-VALIDATE-RELATION.
       END PROGRAM S14EPVR.
