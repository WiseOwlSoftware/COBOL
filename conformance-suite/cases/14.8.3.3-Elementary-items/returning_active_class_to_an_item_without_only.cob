*>--- conformance-case
*> id: returning_active_class_to_an_item_without_only
*> rules: [GR-14.8.3.3-2, 2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.8.3.3 rule 2 (§2014:14.8.2.2, §2002:14.7.2.2): for a returning item with the ACTIVE-CLASS phrase the
*> rules are those of a SET statement whose sending operand depends on how the method is invoked.
*> Invoked with P, a reference of the class without ONLY, the sending operand has the description of P; invoked with
*> SELF it is described with ACTIVE-CLASS. A receiving item of the class without ONLY takes both
*> (§2023:14.9.39.3 SR12). The control of returning-active-class-by-a-reference-to-an-only-item and
*> returning-active-class-by-self-to-an-only-item.
*> Fails if either INVOKE is refused, or does not deliver the object.
IDENTIFICATION DIVISION.
CLASS-ID. A26AOK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. ME.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RETURNING L.
P1.
    SET L TO SELF.
END METHOD ME.
METHOD-ID. BY-SELF.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 Z USAGE OBJECT REFERENCE A26AOK.
PROCEDURE DIVISION.
P1.
    INVOKE SELF "ME" RETURNING Z
    IF Z = SELF DISPLAY "SELF" ELSE DISPLAY "SELF WRONG" END-IF.
END METHOD BY-SELF.
END OBJECT.
END CLASS A26AOK.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26AOM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS A26AOK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE OBJECT REFERENCE A26AOK.
01 Q USAGE OBJECT REFERENCE A26AOK.
PROCEDURE DIVISION.
M-P.
    INVOKE A26AOK "NEW" RETURNING P
    INVOKE P "ME" RETURNING Q
    IF Q = P DISPLAY "REFERENCE" ELSE DISPLAY "REFERENCE WRONG" END-IF
    INVOKE P "BY-SELF"
    GOBACK.
END PROGRAM A26AOM.
