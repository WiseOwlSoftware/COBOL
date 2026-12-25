*>--- conformance-case
*> id: pb3540_commit_in_object_method
*> rules: [SR-14.9.7.3-1, SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: strong14-commit-outside-method-legal
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:14.9.7.3 SR1: "This statement shall not be specified in
*> a recursive source element." Methods are always recursive
*> (8.6.6). 9.1.18.6 also says that the COMMIT statement is not
*> permitted in the methods of a class, so no program can break
*> SR1 alone here. Fails if the marked line is accepted in
*> silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. S14CMO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S14CMG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE S14CMG.
PROCEDURE DIVISION.
    INVOKE S14CMG "NEW" RETURNING O
    INVOKE O "DOWORK"
    COMMIT
    DISPLAY "COMMIT METHOD"
    GOBACK.
END PROGRAM S14CMO.
IDENTIFICATION DIVISION.
CLASS-ID. S14CMG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. DOWORK.
PROCEDURE DIVISION.
MMAIN.
    COMMIT. *> <<
END METHOD DOWORK.
END OBJECT.
END CLASS S14CMG.
