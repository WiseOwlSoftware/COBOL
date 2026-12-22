      *>--- conformance-case
      *> id: pb7676_factory_new_by_name
      *> rules: [2002-GR-16.1.2.1-1, 2002-GR-9.3.5-L2.1,
      *>     2002-GR-14.8.22.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7676 at COBOL-2002: New and FactoryObject, the
      *> standard class BASE's methods, invoked through a universal
      *> object reference into a typed receiving item, bind by name.
      *> 16.1.2.1 GR1 (OK §2002:16.1.2.1 GR1): FactoryObject "returns
      *> a reference to the factory object associated with that
      *> class", and its NOTE shows the pattern this program runs:
      *> "Invoke anObject "FactoryObject" returning aFactoryObject /
      *> Invoke aFactoryObject "someFactoryMethodName"".
      *> 9.3.5 (OK §2002:9.3.5 GRL2.1): "if a method with the
      *> method-name specified in the invocation is defined in the
      *> class of the object, that method is bound" - by the NAME,
      *> with no signature match (2014's 9.3.6, whose answer for
      *> this program is EC-OO-METHOD: 9.3.6-Method-invocation/
      *> pb7676_factory_new_no_match). 14.8.22.3 GR7b (OK) sets
      *> EC-OO-METHOD only "If the method is not found". GR7c (OK
      *> §2002:14.8.22.3 GR7c): through a universal reference the
      *> 14.7 conformance applies, and a violation sets
      *> EC-OO-UNIVERSAL "if checking for it is enabled"; it is not
      *> enabled here. A typed receiving item opposite New's
      *> ACTIVE-CLASS item is such a violation (14.7.2.2 rule 2 d),
      *> OK §2002:14.7.2.2 SR2d: the universal identifier-1 is the
      *> sending operand, which 14.8.35.2 SR12 does not list), so
      *> with checking off nothing is set, the method runs and
      *> GR8 places its result in identifier-4.
      *> A user-defined factory method invoked the same way (MAKE,
      *> returning an item described with C7676P; MAKEAC, with
      *> ACTIVE-CLASS) binds by name too.
      *> A leg fails if the run ends in EC-OO-METHOD, or if a method
      *> that binds by name does not run, or if New creates an
      *> object of a class other than the factory's.
      *> DERIVATION:
      *>   P object's FactoryObject -> FACT; FACT "New" -> INST2:
      *>     a new C7676P object               -> P-INSTANCE, NEW OBJ
      *>   C object's FactoryObject -> FACT; FACT "NEW" -> INST2:
      *>     New creates the factory's class     -> C-INSTANCE
      *>   universal U (the C object) "FactoryObject" -> FPC
      *>     (FACTORY OF C7676P); FPC "New" -> INST2   -> C-INSTANCE
      *>   FACT "MAKE" -> INST2 (SELF "New" in C's factory)
      *>                                         -> C-INSTANCE
      *>   FACT "MAKEAC" -> INST2                -> C-INSTANCE
       IDENTIFICATION DIVISION.
       CLASS-ID. C7676P INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE C7676P.
       PROCEDURE DIVISION RETURNING R.
           INVOKE SELF "New" RETURNING R.
       END METHOD MAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKEAC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING RA.
           INVOKE SELF "New" RETURNING RA.
       END METHOD MAKEAC.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHAT.
       PROCEDURE DIVISION.
           DISPLAY "P-INSTANCE".
       END METHOD WHAT.
       END OBJECT.
       END CLASS C7676P.
       IDENTIFICATION DIVISION.
       CLASS-ID. C7676C INHERITS C7676P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7676P.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHAT OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-INSTANCE".
       END METHOD WHAT.
       END OBJECT.
       END CLASS C7676C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7676A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7676P
           CLASS C7676C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INST USAGE OBJECT REFERENCE C7676P.
       01 INST2 USAGE OBJECT REFERENCE C7676P.
       01 CINST USAGE OBJECT REFERENCE C7676P.
       01 FPC USAGE OBJECT REFERENCE FACTORY OF C7676P.
       01 FACT USAGE OBJECT REFERENCE.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE C7676P "New" RETURNING INST
           INVOKE INST "FactoryObject" RETURNING FACT
           INVOKE FACT "New" RETURNING INST2
           INVOKE INST2 "WHAT"
           IF INST2 = INST DISPLAY "SAME" ELSE DISPLAY "NEW OBJ"
           END-IF
           INVOKE C7676C "New" RETURNING CINST
           INVOKE CINST "FactoryObject" RETURNING FACT
           INVOKE FACT "NEW" RETURNING INST2
           INVOKE INST2 "WHAT"
           SET U TO CINST
           INVOKE U "FactoryObject" RETURNING FPC
           INVOKE FPC "New" RETURNING INST2
           INVOKE INST2 "WHAT"
           INVOKE FACT "MAKE" RETURNING INST2
           INVOKE INST2 "WHAT"
           INVOKE FACT "MAKEAC" RETURNING INST2
           INVOKE INST2 "WHAT"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM P7676A.
