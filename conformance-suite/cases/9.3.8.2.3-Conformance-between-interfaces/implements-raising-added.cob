*>--- conformance-case
*> id: implements-raising-added
*> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-9, 2002-GR-9.3.7.1.2-9]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-raising-added-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 9): "If the RAISING phrase is specified in the procedure division header of the method in
*> interface-1, the corresponding method in interface-2 specifies the RAISING phrase".
*> The method of the class has a RAISING phrase and the prototype has none. The control has the phrase in both.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD35I.
PROCEDURE DIVISION.
METHOD-ID. M.
PROCEDURE DIVISION.
END METHOD M.
END INTERFACE ICD35I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD35C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD35I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD35I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
PROCEDURE DIVISION RAISING EC-USER-ICD35.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD35C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD35M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD35M.
