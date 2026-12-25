*>--- conformance-case
*> id: implements-with-fewer-parameters
*> rules: [GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1, 2002-GR-9.3.7.1.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-with-fewer-parameters-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 1): "The number of parameters are the same, with consistent BY REFERENCE and BY VALUE
*> specifications."
*> The prototype has two parameters and the method has one.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD34I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X.
01 Q PIC X.
PROCEDURE DIVISION USING P Q.
END METHOD M.
END INTERFACE ICD34I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD34C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD34I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD34I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD34C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD34M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD34M.
