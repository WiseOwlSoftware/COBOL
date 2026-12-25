*>--- conformance-case
*> id: returning-factory-of-active-class-to-an-object
*> rules: [GR-14.8.3.3-2, 2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: returning_factory_of_active_class_to_a_factory_item
*> source-format: free
*>---
*> §2023:14.8.3.3 rule 2 (§2014:14.8.2.2, §2002:14.7.2.2): for a returning item with the ACTIVE-CLASS phrase the
*> rules are those of a SET statement whose receiving operand is the returning item in the activating element and
*> whose sending operand has the FACTORY phrase as the returning item of the method has.
*> The method returns a factory object, and the receiving item is described for objects of the class. The program
*> that has the statement is not called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
CLASS-ID. ACFKC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. TAKE.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "TAKEN".
END METHOD TAKE.
IDENTIFICATION DIVISION.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION RETURNING L.
P1.
    SET L TO NULL.
END METHOD GIVE.
END OBJECT.
END CLASS ACFKC.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACFM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ACFM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACFC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ACFKC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X USAGE OBJECT REFERENCE ACFKC ONLY.
01 Y USAGE OBJECT REFERENCE FACTORY OF ACFKC ONLY.
PROCEDURE DIVISION.
P1.
    INVOKE ACFKC "NEW" RETURNING X
    INVOKE X "GIVE" RETURNING X *> <<
    GOBACK.
END PROGRAM ACFC.
