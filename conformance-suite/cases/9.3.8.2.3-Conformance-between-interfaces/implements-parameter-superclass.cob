*>--- conformance-case
*> id: implements-parameter-superclass
*> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2, 2002-GR-9.3.7.1.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: suite14_object_parameters_same_description
*> source-format: free
*>---
*> §2023:9.3.8.2.3 2) c): "If the parameter in interface-2 is described with an object-class-name, the corresponding
*> parameter in interface-1 is described with the same object-class-name".
*> The parameter is of class ICM03Y in the interface and of its superclass ICM03X in the class. Such a method could
*> serve every argument of the prototype, and the rule still asks for the same class. Fails if a compiler checks the
*> parameters by contravariance.
IDENTIFICATION DIVISION.
CLASS-ID. ICM03X INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS ICM03X.
IDENTIFICATION DIVISION.
CLASS-ID. ICM03Y INHERITS FROM ICM03X.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ICM03X.
END CLASS ICM03Y.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICM03I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ICM03Y.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE ICM03Y.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICM03I.
IDENTIFICATION DIVISION.
CLASS-ID. ICM03C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS ICM03X
    INTERFACE ICM03I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICM03I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE ICM03X.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICM03C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICM03M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICM03M.
