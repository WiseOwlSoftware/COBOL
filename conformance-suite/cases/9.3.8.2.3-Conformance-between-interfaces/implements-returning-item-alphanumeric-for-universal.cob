*>--- conformance-case
*> id: implements-returning-item-alphanumeric-for-universal
*> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5, 2002-GR-9.3.7.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-alphanumeric-for-universal-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 5) a): "If the returning item in interface-2 is a universal object reference, the corresponding
*> returning item in interface-1 is an object reference."
*> The returning item of the prototype is universal, that of the method is PIC X(4). The control returns an object
*> reference described with a class, which the rule allows.
IDENTIFICATION DIVISION.
CLASS-ID. ICD33X INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS ICD33X.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD33I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ICD33X.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD33I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD33C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS ICD33X
    INTERFACE ICD33I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD33I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD33C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD33M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD33M.
