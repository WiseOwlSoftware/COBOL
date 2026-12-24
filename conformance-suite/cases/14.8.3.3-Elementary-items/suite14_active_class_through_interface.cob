      *>--- conformance-case
      *> id: suite14_active_class_through_interface
      *> rules: [GR-14.8.3.3-2, 2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.2 SR2b3: "described with an interface-name, the
      *> sending object reference is a universal object reference"
      *> The method returns an ACTIVE-CLASS reference and is invoked
      *> through a reference described with an interface-name. The
      *> conformance rules take a universal object reference as the
      *> sender, which the universal receiver accepts.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WN2MDDSI.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
       END METHOD ME.
       END INTERFACE WN2MDDSI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WN2MDDSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WN2MDDSI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WN2MDDSI.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
       M-P.
           SET L TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS WN2MDDSC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WN2MDDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WN2MDDSC
           INTERFACE WN2MDDSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WN2MDDSC.
       01 I USAGE OBJECT REFERENCE WN2MDDSI.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WN2MDDSC "NEW" RETURNING O
           SET I TO O
           INVOKE I "ME" RETURNING U
           IF U = O DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
       END PROGRAM WN2MDDS.
