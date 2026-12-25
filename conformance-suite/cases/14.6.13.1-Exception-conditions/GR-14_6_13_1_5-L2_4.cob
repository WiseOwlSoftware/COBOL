      *>--- conformance-case
      *> id: GR-14_6_13_1_5-L2_4
      *> rules: [GR-14.6.13.1.5-L2.4, 2014-GR-14.6.12.1.4-L2.4,
      *>    GR-14.6.13.1.6-T13.82, 2014-GR-14.6.12.1.5-T14.57]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5: with no applicable USE statement for the
      *> object and no PROPAGATE ON directive in the activating
      *> program, "execution of the EXIT or GOBACK statement in the
      *> activated element is as if EXCEPTION EC-OO-EXCEPTION were
      *> specified in the RAISING phrase, instead of an exception
      *> object." SUBPROG ends with GOBACK RAISING, SUBPROG2 with EXIT
      *> PROGRAM RAISING; the header of each names the class of the
      *> object. MAINPROG has a procedure for EC-OO-EXCEPTION alone and
      *> resumes at the statement after the CALL.
      *> Fails if the object is dropped: a line EC-OO-EXCEPTION is
      *> missing.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-ERR-PARA.
           DISPLAY "EC-OO-EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL "SUBPROG"
           DISPLAY "RETURNED"
           CALL "SUBPROG2"
           DISPLAY "RETURNED FROM EXIT PROGRAM"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXCA.
       PROCEDURE DIVISION RAISING EXCA.
           INVOKE EXCA "New" RETURNING OBJ
           GOBACK RAISING OBJ.
       END PROGRAM SUBPROG.
       PROGRAM-ID. SUBPROG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXCA.
       PROCEDURE DIVISION RAISING EXCA.
           INVOKE EXCA "New" RETURNING OBJ
           EXIT PROGRAM RAISING OBJ.
       END PROGRAM SUBPROG2.
