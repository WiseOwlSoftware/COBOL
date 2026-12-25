*>--- conformance-case
*> id: implements-returning-item-universal-for-class
*> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5, 2002-GR-9.3.7.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: suite14_object_returning_covariant
*> source-format: free
*>---
*> §2023:9.3.8.2.3 5) c) 2.: "If the returning item in interface-2 is described without the ONLY phrase, the returning
*> item in interface-1 shall be described with the same object-class-name or a subclass of that object-class-name."
*> The prototype returns a reference to an object of ICM07X, the method a universal object reference, which is
*> described with no class. Fails if a compiler takes a universal reference as conforming to every class.
IDENTIFICATION DIVISION.
CLASS-ID. ICM07X INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS ICM07X.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM07I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ICM07X.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE ICM07X.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICM07I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM07C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM07I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM07I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE.
PROCEDURE DIVISION RETURNING R.
    SET R TO NULL.
END METHOD M.
END OBJECT.
END CLASS ICM07C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM07M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM07M.
