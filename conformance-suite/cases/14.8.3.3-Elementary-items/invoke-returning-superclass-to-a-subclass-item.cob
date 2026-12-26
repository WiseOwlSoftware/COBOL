*>--- conformance-case
*> id: invoke-returning-superclass-to-a-subclass-item
*> rules: [GR-14.8.3.3-1, 2014-SR-14.8.2.2-1, 2002-SR-14.7.2.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: invoke_returning_superclass_to_a_superclass_item
*> source-format: free
*>---
*> §2023:14.8.3.3 rule 1 (§2014:14.8.2.2, §2002:14.7.2.2): the conformance rules "are the same as if a SET statement were
*> performed in the activated runtime element with the returning item in the activated element as the sending operand and
*> the corresponding returning item in the activating element as the receiving operand." The activated element is a method.
*> GIVE returns an object reference of the superclass and the item of the INVOKE statement is one of the subclass, which a
*> SET statement does not accept. Fails if a compiler checks the returning item of a CALL statement alone.
IDENTIFICATION DIVISION.
CLASS-ID. IRSUBP INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. WHO.
PROCEDURE DIVISION.
P1.
    DISPLAY "THE SUPERCLASS".
END METHOD WHO.
END OBJECT.
END CLASS IRSUBP.
IDENTIFICATION DIVISION.
CLASS-ID. IRSUBC INHERITS FROM IRSUBP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS IRSUBP.
END CLASS IRSUBC.
IDENTIFICATION DIVISION.
CLASS-ID. IRSUBH INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS IRSUBP.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE IRSUBP.
PROCEDURE DIVISION RETURNING L.
P1.
    INVOKE IRSUBP "NEW" RETURNING L
    GOBACK.
END METHOD GIVE.
END FACTORY.
END CLASS IRSUBH.
IDENTIFICATION DIVISION.
PROGRAM-ID. IRSUBM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS IRSUBP
    CLASS IRSUBC
    CLASS IRSUBH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D USAGE OBJECT REFERENCE IRSUBC.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE IRSUBH "GIVE" RETURNING D *> <<
    INVOKE D "WHO"
    STOP RUN.
END PROGRAM IRSUBM.
