      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2opr01_property_named_in_repository
      *> rules: [2002-SR-8.4.2.9.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR1 - "Property-name-1 shall be an object
      *> property specified in the REPOSITORY paragraph." BAL is named by
      *> PROPERTY BAL in G2OPR01's REPOSITORY paragraph, so BAL OF A is a
      *> legal object-property identifier. BAL PIC 9(4) PROPERTY in the
      *> instance working-storage defines a get method (§2002:13.16.40.3
      *> GR1, "If the GET phrase is not specified") and a set method
      *> (§2002:13.16.40.3 GR2, "If the SET phrase is not specified").
      *>   MOVE 1234 TO BAL OF A: a receiving use, the set method
      *>   (§2002:8.4.2.9.3 GR2); DISPLAY BAL OF A: a sending use, the
      *>   get method (§2002:8.4.2.9.3 GR1) -> "BAL=1234".
      *> The sibling g2opr02-property-not-in-repository omits PROPERTY
      *> BAL and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPRC
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE G2OPRC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPRC "NEW" RETURNING A.
           MOVE 1234 TO BAL OF A.
           DISPLAY "BAL=" BAL OF A.
           GOBACK.
       END PROGRAM G2OPR01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPRC.
      *>--- test
      *> id: g2opr02-property-not-in-repository
      *> rules: [2002-SR-8.4.2.9.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR1 - "Property-name-1 shall be an object
      *> property specified in the REPOSITORY paragraph." G2OPR02's
      *> REPOSITORY names the class G2OPRD but no PROPERTY BAL, so the
      *> object-property identifiers BAL OF A violate SR1 although G2OPRD
      *> does define the property BAL (§2002:13.16.40.3 GR1). The refusal
      *> is expected at the first BAL OF A (the MOVE line). The accepted
      *> sibling g2opr01_property_named_in_repository differs only by
      *> PROPERTY BAL in the REPOSITORY paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE G2OPRD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPRD "NEW" RETURNING A.
           MOVE 1234 TO BAL OF A.
           DISPLAY "BAL=" BAL OF A.
           STOP RUN.
       END PROGRAM G2OPR02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPRD INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPRD.
      *>--- test
      *> id: g2opr04-factory-property-sender-no-get
      *> rules: [2002-SR-8.4.2.9.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR3 - "If the object property is used as a
      *> sending item, a get property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1." This case takes
      *> the class-name-1 (factory object) arm: PV is described
      *> PROPERTY WITH NO GET, so no get property method exists
      *> (§2002:13.16.40.3), and PV OF ... is written as a sending item.
      *> The receiving use of the same property just before it is legal
      *> (its set method exists) and the class is otherwise valid, so
      *> the only ground for refusal is SR3; the refusal is expected on
      *> the line that uses PV as a sending item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR04C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR04C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO PV OF G2OPR04C.
           MOVE PV OF G2OPR04C TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR04.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS G2OPR04C.
      *>--- test
      *> id: g2opr06-instance-property-sender-no-get
      *> rules: [2002-SR-8.4.2.9.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR3 - "If the object property is used as a
      *> sending item, a get property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1." This case takes
      *> the identifier-1 (instance object) arm: PV is described
      *> PROPERTY WITH NO GET, so no get property method exists
      *> (§2002:13.16.40.3), and PV OF ... is written as a sending item.
      *> The receiving use of the same property just before it is legal
      *> (its set method exists) and the class is otherwise valid, so
      *> the only ground for refusal is SR3; the refusal is expected on
      *> the line that uses PV as a sending item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR06C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR06C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPR06C "NEW" RETURNING O.
           MOVE 7 TO PV OF O.
           MOVE PV OF O TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR06.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR06C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPR06C.
      *>--- test
      *> id: g2opr03_property_accessor_present
      *> rules: [2002-SR-8.4.2.9.2-3, 2002-SR-8.4.2.9.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR3 - "If the object property is used as a
      *> sending item, a get property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1."
      *> §2002:8.4.2.9.2 SR4 - the same for a receiving item and a set
      *> property method. Each requirement applies only to its own use,
      *> so every reference below is legal:
      *>  - FCNT, a factory property with both methods (§2002:13.16.40.3
      *>    GR1 and GR2 define them for PROPERTY without WITH NO), set and
      *>    read through class-name-1: "FCNT=7"
      *>  - FRO, a factory property WITH NO SET, used only as a sender
      *>    (SR3 holds, SR4 does not apply): "FRO=3"
      *>  - FWO, a factory property WITH NO GET, used only as a receiver
      *>    (SR4 holds, SR3 does not apply); no output
      *>  - IVAL, an instance property with both methods, set and read
      *>    through identifier-1: "IVAL=5"
      *>  - IRO, an instance property WITH NO SET, used as a sender:
      *>    "IRO=4"; IWO, WITH NO GET, used as a receiver; no output
      *> The refusals of the missing-method uses are g2opr04 to g2opr07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR03C
           PROPERTY FCNT
           PROPERTY FRO
           PROPERTY FWO
           PROPERTY IVAL
           PROPERTY IRO
           PROPERTY IWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR03C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO FCNT OF G2OPR03C.
           MOVE FCNT OF G2OPR03C TO W.
           DISPLAY "FCNT=" W.
           MOVE FRO OF G2OPR03C TO W.
           DISPLAY "FRO=" W.
           MOVE 9 TO FWO OF G2OPR03C.
           INVOKE G2OPR03C "NEW" RETURNING O.
           MOVE 5 TO IVAL OF O.
           MOVE IVAL OF O TO W.
           DISPLAY "IVAL=" W.
           MOVE IRO OF O TO W.
           DISPLAY "IRO=" W.
           MOVE 8 TO IWO OF O.
           GOBACK.
       END PROGRAM G2OPR03.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR03C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FCNT PIC 9 VALUE 0 PROPERTY.
       01  FRO  PIC 9 VALUE 3 PROPERTY WITH NO SET.
       01  FWO  PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IVAL PIC 9 VALUE 0 PROPERTY.
       01  IRO  PIC 9 VALUE 4 PROPERTY WITH NO SET.
       01  IWO  PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPR03C.
      *>--- test
      *> id: g2opr05-factory-property-receiver-no-set
      *> rules: [2002-SR-8.4.2.9.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR4 - "If the object property is used as a
      *> receiving item, a set property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1." This case takes
      *> the class-name-1 (factory object) arm: PV is described
      *> PROPERTY WITH NO SET, so no set property method exists
      *> (§2002:13.16.40.3), and PV OF ... is written as a receiving
      *> item.
      *> The sending use of the same property just before it is legal
      *> (its get method exists) and the class is otherwise valid, so
      *> the only ground for refusal is SR4; the refusal is expected on
      *> the line that uses PV as a receiving item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR05C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR05C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE PV OF G2OPR05C TO W.
           MOVE 7 TO PV OF G2OPR05C.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR05.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR05C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS G2OPR05C.
      *>--- test
      *> id: g2opr07-instance-property-receiver-no-set
      *> rules: [2002-SR-8.4.2.9.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR4 - "If the object property is used as a
      *> receiving item, a set property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1." This case takes
      *> the identifier-1 (instance object) arm: PV is described
      *> PROPERTY WITH NO SET, so no set property method exists
      *> (§2002:13.16.40.3), and PV OF ... is written as a receiving
      *> item.
      *> The sending use of the same property just before it is legal
      *> (its get method exists) and the class is otherwise valid, so
      *> the only ground for refusal is SR4; the refusal is expected on
      *> the line that uses PV as a receiving item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR07C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR07C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPR07C "NEW" RETURNING O.
           MOVE PV OF O TO W.
           MOVE 7 TO PV OF O.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR07.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR07C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPR07C.
