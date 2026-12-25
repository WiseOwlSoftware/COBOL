      *>--- conformance-case
      *> id: factory_object_raised_with_no_factory_in_the_header
      *> rules: [2014-GR-14.6.12.1.4-L2.1, 2002-GR-14.5.12.1.4-L2.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.4 (§2002:14.5.12.1.4 likewise): an object
      *> whose class is in the RAISING phrase is propagated only if
      *> "the presence or absence of the FACTORY phrase is the same in
      *> the description of the object reference raised by the EXIT or
      *> GOBACK statement as in the RAISING phrase of the procedure
      *> division header"; otherwise the statement "is as if EXCEPTION
      *> EC-OO-EXCEPTION were specified in the RAISING phrase". X is
      *> FACTORY OF ACTIVE-CLASS and the header names the class without
      *> FACTORY. The statement is legal: for a reference described
      *> with ACTIVE-CLASS the syntax rule of GOBACK asks for the class
      *> in the RAISING phrase alone (§2014:14.9.17.2 SR4 c; in 2002
      *> GOBACK in a method is EXIT METHOD, §2002:14.8.13.2 SR5 c). A
      *> compiler that compares the FACTORY phrase only when the header
      *> has it displays OBJECT.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. FORWFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING FORWFC.
       M1-P.
           SET X TO SELF
           GOBACK RAISING X.
       END METHOD M1.
       END FACTORY.
       END CLASS FORWFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FORWFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FORWFC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT FORWFC.
       D1-P.
           DISPLAY "OBJECT"
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D2-P.
           DISPLAY "EC-OO-EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           INVOKE FORWFC "M1"
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM FORWFM.
