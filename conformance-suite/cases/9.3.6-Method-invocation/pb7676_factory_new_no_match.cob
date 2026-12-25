      *>--- conformance-case
      *> id: pb7676_factory_new_no_match
      *> rules: [GR-9.3.6-L2.6, GR-9.3.6-L3.1, GR-9.3.6-L3.6,
      *>    GR-16.1-p1, GR-16.2.1.1-p1, GR-16.2.2.1-p1,
      *>    2014-GR-9.3.6-L3.1, 2014-GR-16.2.1-p1, 2014-GR-16.2.2-p1,
      *>    2014-GR-9.3.6-L2.6, 2014-GR-9.3.6-L3.6, 2014-GR-16.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7676 from COBOL-2014: the standard class BASE's
      *> New, invoked through a universal object reference holding
      *> a factory object, is bound only when the invocation MATCHES
      *> its method resolution signature (COBOL-2002 binds it by
      *> name: 16.1@2002-BASE-class/pb7676_factory_new_by_name).
      *> 9.3.6 (OK §2023:9.3.6 GRL2.1; OK §2014:9.3.6 item L2.1):
      *> "that method is an exact match between the method
      *> invocation and the method resolution signature"; match
      *> rule 1 (OK §2023:9.3.6 GRL3.1): "if there is no returning
      *> item in the invocation there shall be no returning item in
      *> the invoked method"; rule 6 (OK §2023:9.3.6 GRL3.6): the
      *> method's returning item "may be a sending item in a SET
      *> statement with the returning item as the receiving item".
      *> 16.2 gives New "usage object reference active-class", whose
      *> class is the class containing the item, BASE (14.9.39.3
      *> SR12 b) 2.), so a receiving item described with C7676R is
      *> no SET receiver of it, and a universal one is. A method
      *> that matches nowhere: GRL2.6 (OK §2023:9.3.6 GRL2.6)
      *> "otherwise, the EC-OO-METHOD exception condition is set to
      *> exist", and nothing is invoked.
      *> A leg fails if New runs for an invocation it does not
      *> match, or if the matching leg does not deliver.
      *> DERIVATION (each receiving item starts NULL):
      *>   t1 FACT "New" -> INST2 (C7676R)  no match   EC-OO-METHOD
      *>   t2 FACT "New", no RETURNING      no match   EC-OO-METHOD
      *>   t3 FACT "New" -> U (universal)   match      P-INSTANCE
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. C7676R INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHAT.
       PROCEDURE DIVISION.
           DISPLAY "P-INSTANCE".
       END METHOD WHAT.
       END OBJECT.
       END CLASS C7676R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7676C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7676R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INST USAGE OBJECT REFERENCE C7676R.
       01 INST2 USAGE OBJECT REFERENCE C7676R.
       01 FACT USAGE OBJECT REFERENCE.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE C7676R "New" RETURNING INST
           INVOKE INST "FactoryObject" RETURNING FACT
           INVOKE FACT "New" RETURNING INST2
           IF INST2 = NULL DISPLAY "t1 NULL" ELSE DISPLAY "t1 SET"
           END-IF
           INVOKE FACT "New"
           DISPLAY "t2 DONE"
           INVOKE FACT "New" RETURNING U
           INVOKE U "WHAT"
           DISPLAY "END".
           STOP RUN.
       END PROGRAM P7676C.
