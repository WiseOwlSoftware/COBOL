*>--- conformance-case
*> id: implements-second-parameter-picture-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-second-parameter-picture-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ALIGNED, ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The first parameter has one description in the interface and in the class; the second is PIC X(4) in the interface
*> and PIC X(5) in the class. Fails if a compiler compares only the first pair of parameters.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM05I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(4).
01 B PIC X(4).
PROCEDURE DIVISION USING A B.
END METHOD M.
END INTERFACE ICM05I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM05C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM05I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM05I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(4).
01 B PIC X(5).
PROCEDURE DIVISION USING A B.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICM05C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM05M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM05M.
