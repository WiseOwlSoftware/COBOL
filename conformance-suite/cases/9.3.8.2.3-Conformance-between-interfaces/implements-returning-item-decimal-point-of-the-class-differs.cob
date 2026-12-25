*>--- conformance-case
*> id: implements-returning-item-decimal-point-of-the-class-differs
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-decimal-point-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "Comma picture symbols match if and only if the DECIMAL-POINT IS COMMA clause is in effect
*> for both or for neither of these interfaces." The returning item is PIC ZZ9,99 in both; the implementing class has the
*> clause and the interface has not, the reverse of implements-returning-item-decimal-point-differs.
*> Fails if the clause is looked for in the class only when the interface has it.
IDENTIFICATION DIVISION.
INTERFACE-ID. IRCOI.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC ZZ9,99.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE IRCOI.
IDENTIFICATION DIVISION.
CLASS-ID. IRCOC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
REPOSITORY.
    CLASS BASE
    INTERFACE IRCOI.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS IRCOI.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC ZZ9,99.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS IRCOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. IRCOM.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM IRCOM.
