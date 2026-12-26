*>--- conformance-case
*> id: own_method_does_not_match_and_an_inherited_one_does
*> rules: [GR-9.3.6-L2.4, 2014-GR-9.3.6-L2.4]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, step 4: "otherwise, each inherited class upward in the hierarchy of inheritance is
*> inspected in the order in which the hierarchy is specified in the INHERITS clause until either one or more methods
*> with the method-name specified in the invocation is defined in the inspected class and one or more of those methods
*> match between the method invocation and the method resolution signature".
*> OWNSUB inherits M from OWNSUP and defines another M. The two differ in the first parameter alone: a group in the
*> inherited one and PIC X(4) in the own one, which conform to each other (§2023:9.3.8.2.3) and are different method
*> resolution signatures. The second parameter of both is PIC 9(4), and N3, PIC 9(3) and passed by content, matches it
*> but not exactly, so steps 1 and 2 bind nothing.
*> GR, a group passed by reference, matches the parameter that is a group and not the one with a PICTURE clause (match rule
*> 3 e)). So the M of the class of the object does not match (step 3), and step 4 binds the M of OWNSUP, through a
*> reference of either class. EL, a PIC X(4) item, matches the M of OWNSUB: that class does define a method of the name.
*> A compiler that inspects the inherited classes only when the class of the object defines no M does not run the
*> inherited one.
IDENTIFICATION DIVISION.
CLASS-ID. OWNSUP INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 E PIC X(4).
LINKAGE SECTION.
01 P.
    05 P1 PIC X(4).
01 Q PIC 9(4).
PROCEDURE DIVISION USING P Q.
    MOVE Q TO E
    DISPLAY "INHERITED " P1 " " E.
END METHOD M.
END OBJECT.
END CLASS OWNSUP.
IDENTIFICATION DIVISION.
CLASS-ID. OWNSUB INHERITS FROM OWNSUP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OWNSUP.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 E PIC X(4).
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC 9(4).
PROCEDURE DIVISION USING P Q.
    MOVE Q TO E
    DISPLAY "OWN " P " " E.
END METHOD M.
END OBJECT.
END CLASS OWNSUB.
IDENTIFICATION DIVISION.
PROGRAM-ID. OWNMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OWNSUP
    CLASS OWNSUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE OWNSUP.
01 S USAGE OBJECT REFERENCE OWNSUB.
01 GR.
    05 GR1 PIC X(4) VALUE "GRUP".
01 EL PIC X(4) VALUE "ELEM".
01 N3 PIC 9(3) VALUE 125.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE OWNSUB "NEW" RETURNING S
    SET O TO S
    INVOKE S "M" USING EL BY CONTENT N3
    INVOKE O "M" USING GR BY CONTENT N3
    INVOKE S "M" USING GR BY CONTENT N3
    STOP RUN.
END PROGRAM OWNMAIN.
