*>--- conformance-case
*> id: implements-with-more-parameters
*> rules: [GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1, 2002-GR-9.3.7.1.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-with-fewer-parameters-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 1): "The number of parameters are the same, with consistent BY REFERENCE and BY VALUE
*> specifications."
*> The prototype has one parameter and the method has two. The first of them agrees with that of the prototype.
*> Fails if a compiler compares the parameters of the prototype only and accepts a further one in the method.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD37I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD37I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD37C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD37I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD37I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X.
01 Q PIC X.
PROCEDURE DIVISION USING P Q.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD37C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD37M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD37M.
