*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1502-interface-prototype-redeclares-inherited
*> rules: [SR-11.7.3-4]
*> portable: unverified
*>---
      *> ISO 11.7.3 SR4 b) (cite.py --check 11.7.3 "no inherited method prototype shall have the same method
      *> resolution signature as the method prototype declared by this method definition" -> OK 11.7.3 4) b)):
      *> MQ5J inherits the prototype PING from MQ5I and declares PING again.  OVERRIDE, the only way to redeclare an
      *> inherited method, is forbidden in a prototype (SR2, cite.py --check 11.7.3 "The OVERRIDE phrase shall not
      *> be specified in a method prototype" -> OK 11.7.3 2)), so there is no legal spelling.  The class arm (SR4 a)
      *> was enforced already (COBOL0837); only the interface arm was missing.  COBOL2761.  kb/Work PB1502.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N2.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. MQ5I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE MQ5I.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. MQ5J INHERITS FROM MQ5I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MQ5I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE MQ5J.
*>--- test
*> id: pb1503-property-no-get-plus-explicit-get
*> rules: [SR-11.7.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1503 - ISO/IEC 1989:2023 section 11.7.3 SR5: "If property-name-1 is specified as a data-name in the
      *> working-storage section of the containing object definition, the PROPERTY clause shall not be specified in
      *> the data description entry of that data-name."
      *>   cite.py: OK  11.7.3 5)
      *> The rule is unconditional: WITH NO GET defines no implicit GET, yet the explicit GET PROPERTY BAL still names
      *> a data-name that carries the PROPERTY clause.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE BAL TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS PB1503D.
*>--- test
*> id: pb1503-get-property-active-class
*> rules: [SR-11.7.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1503 - ISO/IEC 1989:2023 section 11.7.3 SR6: "If the GET phrase is specified, ... The returning item
      *> shall not be an object reference described with the ACTIVE-CLASS phrase."
      *>   cite.py: OK  11.7.3 6)
      *> The FACTORY's get property method returns an ACTIVE-CLASS object reference (the factory arm of the rule).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           SET LK-R TO NULL.
       END METHOD.
       END FACTORY.
       END CLASS PB1503B.
*>--- test
*> id: pb1503-set-property-active-class
*> rules: [SR-11.7.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1503 - ISO/IEC 1989:2023 section 11.7.3 SR7: "If the SET phrase is specified, ... The USING parameter
      *> shall not be an object reference described with the ACTIVE-CLASS phrase."
      *>   cite.py: OK  11.7.3 7)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY PEER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK-P.
       MAIN.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS PB1503C.
*>--- test
*> id: pb1503-set-property-two-using
*> rules: [SR-11.7.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1503 - ISO/IEC 1989:2023 section 11.7.3 SR7: "If the SET phrase is specified, then the method shall
      *> have a single USING parameter specified in the procedure division header and no RETURNING phrase."
      *>   cite.py: OK  11.7.3 7)
      *> The set property method names two USING parameters.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1503A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(4).
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       01 LK-B PIC 9(4).
       PROCEDURE DIVISION USING LK-A LK-B.
       MAIN.
           MOVE LK-A TO W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS PB1503A.
*>--- test
*> id: pb6276-method-select-when-hidden-condition-name
*> rules: [SR-13.18.51.3-1, GR-11.7.4-5]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> kb/Work PB6276 -- §2023:11.7.4 GR5 (cite.py --check) "If a given user-defined word is defined in the data division of this method definition and
*> in the data division of the containing object definition, the use of that word in this method refers to the declaration in this method". The
*> object declares the level-88 K; the method declares the data item K (a PIC X), so in the method K is that data item, which is no condition-name,
*> and the SELECT WHEN clause of the method's record names no level-88 entry: §2023:13.18.51.1 (cite.py --check) "The SELECT WHEN clause
*> specifies a condition-name condition under which a record description entry is associated with a record", and a data item is no
*> condition-name. The clause is refused.
*> Why it can fail: the lookup answers the object's level-88 K, which the method's own K hides, and accepts the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6276N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6276D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB6276D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB6276D "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW"
           STOP RUN.
       END PROGRAM PB6276N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6276D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OW PIC X VALUE "Z".
          88 K VALUE "Z".
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R SELECT WHEN K.
          05 K PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB6276D.
