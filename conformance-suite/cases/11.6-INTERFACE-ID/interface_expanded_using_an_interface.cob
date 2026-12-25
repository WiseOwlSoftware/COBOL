      *>--- conformance-case
      *> id: interface_expanded_using_an_interface
      *> rules: [SR-11.6.3-4, GR-11.6.4-4, 2014-SR-11.6.2-4,
      *>    2014-GR-11.6.3-4, 2002-SR-11.5.2-4, 2002-GR-11.5.3-4]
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
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
       END METHOD TAKE.
       END INTERFACE IEUTAKER.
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
