*>--- conformance-case
*> id: implements-second-parameter-by-reference-vs-by-value
*> rules: [GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1, 2002-GR-9.3.7.1.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-second-parameter-by-reference-vs-by-value-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 1): "The number of parameters are the same, with consistent BY REFERENCE and BY VALUE
*> specifications."
*> The first parameter is BY REFERENCE in the interface and in the class. The second is BY VALUE in the interface; in
*> the class no phrase is written before it, so the BY REFERENCE phrase before the first holds for it too (§2023:14.2.3
*> GR4). Fails if a compiler compares the first parameter only, or keeps one passing mode for the whole header.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM01I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(4).
01 N PIC S9(4).
PROCEDURE DIVISION USING BY REFERENCE A BY VALUE N.
END METHOD M.
END INTERFACE ICM01I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM01C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM01I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM01I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(4).
01 N PIC S9(4).
PROCEDURE DIVISION USING BY REFERENCE A N.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICM01C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM01M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM01M.
