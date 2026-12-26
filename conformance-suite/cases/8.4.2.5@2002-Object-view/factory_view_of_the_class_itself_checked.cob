      *>--- conformance-case
      *> id: factory_view_of_the_class_itself_checked
      *> rules: [2002-GR-8.4.2.5.3-3, 2014-GR-8.4.2.5.3-3,
      *>    GR-8.4.3.5.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.5.3 GR3 (§2014:8.4.2.5.3 GR3, §2023:8.4.3.5.4
      *> GR3), of AS FACTORY OF class-name-1 without ONLY: "If the
      *> object referenced by identifier-1 is not the factory object of
      *> class-name-1 or the factory object of a subclass of
      *> class-name-1, the EC-OO-CONFORMANCE exception condition is set
      *> to exist".
      *> OFU references the factory object of FVB itself, so with the
      *> checking on no condition is set: the declarative does not run,
      *> and OFB references that object. The factory object of FVX,
      *> no subclass of FVB, sets the condition, so checking is on.
      *> Fails if the check asks for a subclass and forgets the class
      *> itself: HANDLED and NOT SET stand first.
       >>TURN EC-OO-CONFORMANCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FVMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FVB
           CLASS FVX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OFU USAGE OBJECT REFERENCE.
       01 OFB USAGE OBJECT REFERENCE FACTORY OF FVB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-CONFORMANCE.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET OFB TO NULL.
           SET OFU TO FVB.
           SET OFB TO OFU AS FACTORY OF FVB.
           IF OFB = NULL
               DISPLAY "NOT SET"
           ELSE
               INVOKE OFB "WHO"
           END-IF.
           DISPLAY "AFTER THE CLASS ITSELF".
           SET OFU TO FVX.
           SET OFB TO OFU AS FACTORY OF FVB.
           DISPLAY "AFTER ANOTHER CLASS".
           STOP RUN.
       END PROGRAM FVMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. FVB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "FVB-FACT".
       END METHOD WHO.
       END FACTORY.
       END CLASS FVB.

       IDENTIFICATION DIVISION.
       CLASS-ID. FVX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS FVX.
