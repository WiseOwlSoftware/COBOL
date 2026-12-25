      *>--- conformance-case
      *> id: suite02_raised_object_factory_phrase_differs
      *> rules: [2002-GR-14.5.12.1.4-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: a GOBACK RAISING identifier-1 with another FACTORY
      *> phrase than the header is a syntax error, so only RAISING LAST
      *> EXCEPTION can meet the rule, and no text says which description
      *> it then has: that of F, or that of EXCEPTION-OBJECT, a universal
      *> object reference (§2002:8.4.2.6 SR2), which has no FACTORY
      *> phrase. In the second reading S02RFDA prints EC-OO-EXCEPTION.
      *> §2002:14.5.12.1.4, rule 1 for EXIT and GOBACK: the class of the
      *> object is in the RAISING phrase of the header, but "the presence
      *> or absence of the FACTORY phrase" is not "the same", so the
      *> statement is as if EXCEPTION EC-OO-EXCEPTION were raised.
      *> S02RFDA names the class with FACTORY and raises the factory
      *> object: the caller's procedure for the object runs. S02RFDB names
      *> the class without FACTORY and raises the same object: a compiler
      *> that compares the class alone prints OBJECT again.
      *> The first object ends no run unit: "An exception object is a
      *> non-fatal exception condition" (§2002:14.5.12.1 p9).
      *> The object is raised in the called program first, because GOBACK
      *> RAISING identifier-1 with this difference is a syntax error.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. S02RFDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S02RFDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RFDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02RFDC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT S02RFDC.
       D1-P.
           DISPLAY "OBJECT".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D2-P.
           DISPLAY "EC-OO-EXCEPTION".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S02RFDA"
           DISPLAY "AFTER THE FIRST"
           CALL "S02RFDB"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM S02RFDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RFDA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02RFDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF S02RFDC.
       PROCEDURE DIVISION RAISING FACTORY OF S02RFDC.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT S02RFDC.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       SUB-S SECTION.
       SUB-P.
           SET F TO S02RFDC
           RAISE F
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM S02RFDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RFDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02RFDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF S02RFDC.
       PROCEDURE DIVISION RAISING S02RFDC.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT S02RFDC.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       SUB-S SECTION.
       SUB-P.
           SET F TO S02RFDC
           RAISE F
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM S02RFDB.
