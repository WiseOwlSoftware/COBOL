*>--- conformance-case
*> id: implements-parameter-justified-added
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-justified-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ALIGNED, ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The formal parameter of the method has the JUSTIFIED clause, that of the prototype has not. Fails if a compiler asks
*> only whether each clause of the prototype's parameter stands in the method's parameter.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM04I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(3).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICM04I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM04C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM04I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM04I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(3) JUSTIFIED.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICM04C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM04M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM04M.
