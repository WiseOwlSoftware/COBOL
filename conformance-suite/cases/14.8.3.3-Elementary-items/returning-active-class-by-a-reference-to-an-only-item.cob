*>--- conformance-case
*> id: returning-active-class-by-a-reference-to-an-only-item
*> rules: [GR-14.8.3.3-2, 2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: returning_active_class_to_an_item_without_only
*> source-format: free
*>---
*> §2023:14.8.3.3 rule 2 (§2014:14.8.2.2, §2002:14.7.2.2): for a returning item with the ACTIVE-CLASS phrase the
*> rules are those of a SET statement whose sending operand depends on how the method is invoked.
*> The method is invoked with P, described with the class and without ONLY, so the sending operand has no ONLY phrase
*> either. Q has one, and a sending operand for it "shall be described with the ONLY phrase" (§2023:14.9.39.3 SR12).
*> A compiler that takes the sending operand as ONLY whenever the class is named accepts the marked line.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
CLASS-ID. A26APK INHERITS FROM BASE.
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
01 Z USAGE OBJECT REFERENCE A26APK.
PROCEDURE DIVISION.
P1.
    INVOKE SELF "ME" RETURNING Z
    IF Z = SELF DISPLAY "SELF" ELSE DISPLAY "SELF WRONG" END-IF.
END METHOD BY-SELF.
END OBJECT.
END CLASS A26APK.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26APM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS A26APK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE OBJECT REFERENCE A26APK.
01 Q USAGE OBJECT REFERENCE A26APK ONLY.
PROCEDURE DIVISION.
M-P.
    INVOKE A26APK "NEW" RETURNING P
    INVOKE P "ME" RETURNING Q *> <<
    IF Q = P DISPLAY "REFERENCE" ELSE DISPLAY "REFERENCE WRONG" END-IF
    INVOKE P "BY-SELF"
    GOBACK.
END PROGRAM A26APM.
