      *>--- conformance-case
      *> id: interface_expanded_using_an_interface
      *> rules: [SR-11.6.3-4, GR-11.6.4-4, 2014-SR-11.6.2-4,
      *>    2014-GR-11.6.3-4, 2002-SR-11.5.2-4, 2002-GR-11.5.3-4,
      *>    GR-7.1-p7, 2014-GR-7.1-p7, 2014-GR-8.3.1.1.1-p2,
      *>    2002-GR-7-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR4 (§2014:11.6.2, §2002:11.5.2): "Parameter-name-1
      *> shall be a name specified in a class-specifier or an
      *> interface-specifier in the REPOSITORY paragraph of this
      *> interface definition"; here T, in an interface-specifier.
      *> §2023:11.6.4 GR4 (§2014:11.6.3, §2002:11.5.3): it "shall be
      *> specified within this interface definition only where a
      *> class-name or an interface-name is permitted": in the
      *> interface-specifier and as the interface-name of a USAGE OBJECT
      *> REFERENCE clause.
      *> Fails if the parameter is taken for a class-name only: the
      *> interface is expanded with the interface IEUGREET, whose method
      *> the object of class IEUDOG implements.
      *> §2023:7.1 (§2014:7.1): the expansion of parameterized interfaces
      *> "occurs after the text manipulation stage of processing". When
      *> the text of IEUTAKER is manipulated V is 1, so its method is
      *> TAKE; V is 2 where the interface is expanded.
      *> Fails if the text is taken in at the EXPANDS phrase with the
      *> compilation variables of that place: the method is then TOOK,
      *> and the INVOKE statement of TAKE names no method.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. T is
      *> a parameter-name and V a compilation-variable-name: the program
      *> declares each.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IEUGREET.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE IEUGREET.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IEUTAKER USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       PROCEDURE DIVISION.
       >>IF V = 1
       METHOD-ID. TAKE.
       >>ELSE
       METHOD-ID. TOOK.
       >>END-IF
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
       >>IF V = 1
       END METHOD TAKE.
       >>ELSE
       END METHOD TOOK.
       >>END-IF
       END INTERFACE IEUTAKER.
       >>DEFINE V AS 2 OVERRIDE
       IDENTIFICATION DIVISION.
       CLASS-ID. IEUDOG INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IEUGREET.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IEUGREET.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "WOOF".
       END METHOD GREET.
       END OBJECT.
       END CLASS IEUDOG.
       IDENTIFICATION DIVISION.
       CLASS-ID. IEUHOST INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IEUGREET
           INTERFACE IEUTAKER
           INTERFACE IEUTG EXPANDS IEUTAKER USING IEUGREET.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IEUTG.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE IEUGREET.
       PROCEDURE DIVISION USING X.
           DISPLAY "TAKEN"
           INVOKE X "GREET".
       END METHOD TAKE.
       END OBJECT.
       END CLASS IEUHOST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IEUMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IEUDOG
           CLASS IEUHOST
           INTERFACE IEUGREET
           INTERFACE IEUTAKER
           INTERFACE IEUTG EXPANDS IEUTAKER USING IEUGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE IEUTG.
       01 G USAGE OBJECT REFERENCE IEUGREET.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE IEUHOST "NEW" RETURNING H
           INVOKE IEUDOG "NEW" RETURNING G
           INVOKE H "TAKE" USING G
           STOP RUN.
       END PROGRAM IEUMAIN.
