*>--- conformance-case
*> id: implements-returning-item-unrelated-interface
*> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5, 2002-GR-9.3.7.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-unrelated-interface-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 5) b) 1.: "an object reference described with an interface-name that identifies int-r or an interface
*> described with an INHERITS clause that references int-r".
*> The prototype returns an object reference of the interface ICD43A, the method one of ICD43B, which has no INHERITS
*> clause. Fails if a compiler accepts any interface-name where the prototype has an interface-name.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD43A.
END INTERFACE ICD43A.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD43B.
END INTERFACE ICD43B.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD43I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE ICD43A.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE ICD43A.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD43I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD43C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD43B
    INTERFACE ICD43I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD43I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE ICD43B.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD43C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD43M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD43M.
