      *>--- conformance-case
      *> id: strong14_active_class_object_and_a_factory_raising_phrase
      *> rules: [2002-GR-14.5.12.1.4-L2.1, 2014-GR-14.6.12.1.4-L2.1]
      *> accept: [2002, 2014]
      *> termination: error
      *> requires: [A.3-44]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4, first item 1 for EXIT and GOBACK (2014 the
      *> same, §2014:14.6.12.1.4): the object is propagated only when
      *> its class is in the RAISING phrase of the header "and the
      *> presence or absence of the FACTORY phrase is the same in the
      *> description of the object reference raised"; otherwise it "is
      *> as if EXCEPTION EC-OO-EXCEPTION were specified". That
      *> condition is fatal: when its declarative completes normally
      *> the run unit ends (§2002:14.5.12.1.2 GR2).
      *> A reference to ACTIVE-CLASS may be raised under either header:
      *> the syntax rule asks only that the class "is specified in the
      *> RAISING phrase" (§2002:14.8.13.2 SR5 c, and GOBACK in a method
      *> operates as EXIT METHOD, 14.8.17.3 GR4; §2014:14.9.17.2 SR4 c).
      *> M1 and M2 raise the same object by the same description, with
      *> no FACTORY phrase. The header of M1 has none either: the
      *> declarative for the object runs. The header of M2 says FACTORY
      *> OF: a compiler that compares the class alone displays OBJECT
      *> again and AFTER THE SECOND.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. S14ACFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING S14ACFC.
       M1-P.
           SET X TO SELF
           GOBACK RAISING X.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING FACTORY OF S14ACFC.
       M2-P.
           SET X TO SELF
           GOBACK RAISING X.
       END METHOD M2.
       END OBJECT.
       END CLASS S14ACFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14ACFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S14ACFC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT S14ACFC.
       D1-P.
           DISPLAY "OBJECT".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D2-P.
           DISPLAY "EC-OO-EXCEPTION".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE S14ACFC "NEW" RETURNING O
           INVOKE O "M1"
           DISPLAY "AFTER THE FIRST"
           INVOKE O "M2"
           DISPLAY "AFTER THE SECOND"
           STOP RUN.
       END PROGRAM S14ACF.
