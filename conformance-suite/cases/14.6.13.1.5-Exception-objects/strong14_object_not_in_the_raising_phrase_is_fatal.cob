      *>--- conformance-case
      *> id: strong14_object_not_in_the_raising_phrase_is_fatal
      *> rules: [GR-14.6.13.1.5-L2.1, 2014-GR-14.6.12.1.4-L2.1,
      *>    2002-GR-14.5.12.1.4-L2.1]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5: if the class of the object is not in the
      *> RAISING phrase of the header, "execution of the EXIT or GOBACK
      *> statement is as if EXCEPTION EC-OO-EXCEPTION were specified in
      *> the RAISING phrase ... instead of an exception object and
      *> processing continues as specified in 14.6.13.1.3, Fatal
      *> exception conditions." S14RPB raises an object of S14RPY and
      *> its header names S14RPX. The procedure for the class S14RPY
      *> does not run; the one for EC-OO-EXCEPTION does, completes
      *> normally, and the run unit ends there because the condition is
      *> fatal. If the object itself were propagated, OBJECT OF S14RPY
      *> and AFTER THE CALL would print.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. S14RPX INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S14RPX.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14RPY INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S14RPY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14RPY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION OBJECT S14RPY.
       D-1-P.
           DISPLAY "OBJECT OF S14RPY".
       D-2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D-2-P.
           DISPLAY "EC-OO-EXCEPTION".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           CALL "S14RPB"
           DISPLAY "AFTER THE CALL"
           STOP RUN.
       END PROGRAM S14RPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14RPX
           CLASS S14RPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE S14RPY.
       PROCEDURE DIVISION RAISING S14RPX.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION OBJECT S14RPY.
       D-1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       SUB-S SECTION.
       SUB-P.
           INVOKE S14RPY "NEW" RETURNING OB
           RAISE OB
           DISPLAY "AFTER THE RAISE"
           GOBACK.
       END PROGRAM S14RPB.
