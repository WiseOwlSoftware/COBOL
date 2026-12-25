      *>--- conformance-case
      *> id: super_of_a_class_without_the_property
      *> rules: [GR-8.4.3.8.4-4, 2014-GR-8.4.2.8.3-4,
      *>    2002-GR-8.4.2.8.3-4, SR-14.9.23.3-4, 2014-SR-14.9.22.2-4,
      *>    2002-SR-14.8.22.2-4, GR-8.4.3.9.4-1, 2014-GR-8.4.2.9.3-1,
      *>    2002-GR-8.4.2.9.3-1, GR-8.4.3.9.4-2, 2014-GR-8.4.2.9.3-2,
      *>    2002-GR-8.4.2.9.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> SPPC inherits from SPPA and SPPB. The factory method FB, New,
      *> the property PB and the method MB belong to SPPB alone.
      *> §2023:14.9.23.3 SR4h asks of an INVOKE of SUPER in a factory
      *> method that literal-1 "shall be the name of a method contained
      *> in the factory interface of a class inherited by the class
      *> containing the INVOKE statement", and SPPB is one. A property
      *> asks that its method exist "in the object referenced by
      *> identifier-1" (§2023:8.4.3.9.3 SR3, SR4), and the object has
      *> the methods of SPPB. So each statement is legal. With SPPA OF
      *> SUPER "the search for the method shall include only those
      *> methods defined for object-class-name-1" (§2023:8.4.3.8.4 GR4),
      *> so no method is found and EC-OO-METHOD is set to exist
      *> (§2023:14.9.23.4 GR7b), for a property as well, whose value is
      *> determined "as though the associated get property method were
      *> invoked, in accordance with the rules of the INVOKE statement"
      *> (§2023:8.4.3.9.4 GR1; GR2 for the set property method).
      *> N keeps OLD and PB keeps SET, because no method is executed.
      *> Fails if SPPB is searched after SPPA, or if the property and
      *> the factory methods have another search than an instance
      *> method.
        >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SPPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SPPC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SPPC "MAKE" RETURNING O.
           INVOKE O "GO-IT".
           STOP RUN.
       END PROGRAM SPPMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. SPPA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MA".
       END METHOD MA.
       END OBJECT.
       END CLASS SPPA.

       IDENTIFICATION DIVISION.
       CLASS-ID. SPPB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FB.
       PROCEDURE DIVISION.
           DISPLAY "RAN-FB".
       END METHOD FB.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB PIC X(3) VALUE "PRO" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC X(3).
       01 LR PIC X(3).
       PROCEDURE DIVISION USING LK RETURNING LR.
           DISPLAY "RAN-MB".
           MOVE "RET" TO LR.
       END METHOD MB.
       END OBJECT.
       END CLASS SPPB.

       IDENTIFICATION DIVISION.
       CLASS-ID. SPPC INHERITS FROM SPPA SPPB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SPPA
           CLASS SPPB
           PROPERTY PB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LO.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "  NOT FOUND".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "FACTORY METHOD".
           INVOKE SPPB OF SUPER "FB".
           INVOKE SPPA OF SUPER "FB".
           DISPLAY "NEW".
           INVOKE SPPA OF SUPER "NEW" RETURNING LO.
           INVOKE SPPB OF SUPER "NEW" RETURNING LO.
       END METHOD MAKE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-IT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "  NOT FOUND".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "INSTANCE METHOD".
           INVOKE SPPA OF SUPER "MB" USING N RETURNING N.
           DISPLAY N.
           DISPLAY "INLINE INVOCATION".
           MOVE SPPA OF SUPER :: "MB" (N) TO N.
           DISPLAY N.
           DISPLAY "GET".
           MOVE PB OF SPPA OF SUPER TO N.
           DISPLAY N.
           MOVE PB OF SPPB OF SUPER TO N.
           DISPLAY N.
           DISPLAY "SET".
           MOVE "SET" TO PB OF SPPB OF SUPER.
           MOVE "BAD" TO PB OF SPPA OF SUPER.
           DISPLAY PB OF SPPB OF SUPER.
       END METHOD GO-IT.
       END OBJECT.
       END CLASS SPPC.
