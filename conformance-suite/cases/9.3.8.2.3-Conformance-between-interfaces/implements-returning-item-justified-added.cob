*>--- conformance-case
*> id: implements-returning-item-justified-added
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-justified-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "the corresponding returning item has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC
*> LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The returning item of the method has the JUSTIFIED clause, that of the prototype has not. Fails if a compiler asks
*> only whether each clause of the prototype's returning item stands in the method's returning item.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM09I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICM09I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM09C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM09I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM09I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(3) JUSTIFIED.
PROCEDURE DIVISION RETURNING R.
    MOVE "ABC" TO R.
END METHOD M.
END OBJECT.
END CLASS ICM09C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM09M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM09M.
