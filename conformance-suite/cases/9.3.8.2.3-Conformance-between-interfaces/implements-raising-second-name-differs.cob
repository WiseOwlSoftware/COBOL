*>--- conformance-case
*> id: implements-raising-second-name-differs
*> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-9, 2002-GR-9.3.7.1.2-9]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-raising-second-name-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 9) a): "If an exception-name is specified in the RAISING phrase in interface-1, the corresponding
*> RAISING phrase in interface-2 specifies the same exception-name."
*> The prototype raises EC-USER-ICMA and EC-USER-ICMB. The method raises EC-USER-ICMB, which the prototype names, and
*> EC-USER-ICMC, which it does not. Fails if a compiler looks up only the first name of the method's RAISING phrase.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM10I.
PROCEDURE DIVISION.
METHOD-ID. M.
PROCEDURE DIVISION RAISING EC-USER-ICMA EC-USER-ICMB.
END METHOD M.
END INTERFACE ICM10I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM10C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICM10I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM10I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
PROCEDURE DIVISION RAISING EC-USER-ICMB EC-USER-ICMC.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICM10C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM10M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM10M.
