*>--- conformance-case
*> id: implements-parameter-period-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-period-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "Period picture symbols match if and only if the DECIMAL-POINT IS COMMA clause is in effect for
*> both or for neither of these interfaces." The formal parameter is PIC ZZ9.99 in both: a decimal point in the class, which has
*> not the clause, and an insertion character in the interface, which has it.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPD3I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE IPD3I.
IDENTIFICATION DIVISION.
CLASS-ID. IPD3C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE IPD3I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS IPD3I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS IPD3C.
IDENTIFICATION DIVISION.
PROGRAM-ID. IPD3M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM IPD3M.
