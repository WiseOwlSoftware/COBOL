*>--- conformance-case
*> id: implements-returning-item-universal-for-interface
*> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5, 2002-GR-9.3.7.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: suite14_object_returning_covariant
*> source-format: free
*>---
*> §2023:9.3.8.2.3 5) b): "If the returning item in interface-2 is described with an interface-name that identifies the
*> interface int-r, the corresponding returning item in interface-1 is either of the following": a reference described
*> with an interface-name, or one described with an object-class-name.
*> The prototype returns a reference described with the interface ICM08R, the method a universal object reference, which
*> is neither. Fails if a compiler takes a universal reference as conforming to every interface.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM08R.
PROCEDURE DIVISION.
METHOD-ID. W.
PROCEDURE DIVISION.
END METHOD W.
END INTERFACE ICM08R.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM08I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE ICM08R.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE ICM08R.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICM08I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM08C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM08I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM08I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE.
PROCEDURE DIVISION RETURNING R.
    SET R TO NULL.
END METHOD M.
END OBJECT.
END CLASS ICM08C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM08M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM08M.
