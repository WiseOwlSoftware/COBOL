*>--- conformance-case
*> id: implements-strong-type-for-a-plain-group
*> rules: [GR-9.3.8.2.3-7, 2014-GR-9.3.8.1.2-7, 2002-GR-9.3.7.1.2-7]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: l1c05-oo-strong-type-vs-plain-group-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 7): "If either of the corresponding formal parameters or returning items in interface-1 or
*> interface-2 is a strongly-typed group item, both are of the same type."
*> The parameter of the prototype is a group of four characters without a type, that of the method is a strongly-typed
*> group item of the same length. Fails if a compiler applies the rule only where the item of the prototype is strongly
*> typed.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD45I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 P-F PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD45I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD45C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD45I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD45I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 TT TYPEDEF STRONG.
   05 TT-F PIC X(4).
01 P TYPE TT.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD45C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD45M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD45M.
