*>--- conformance-case
*> id: suite23_class_specifier_finds_the_class
*> rules: [GR-12.3.8.4-6]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.8.4 GR6: "The compiler shall use the information specified for object-class-name-1 together with the external
*> repository to determine the details of the class that is to be used. It is implementor-defined how the information in the
*> class specifier and the external repository are used to determine which class is used."
*> The class-specifiers of S23CSPM leave one class each: CLASS S23CSPA by its name, and CLASS LOCAL-B AS "S23CSPX" by the
*> literal, since "there shall be information in the external repository for the class literal-1" (§2023:12.3.8.3 SR6 a).
*> The class S23CSPB is externalized as S23CSPX by the AS phrase of its CLASS-ID paragraph. The compiler finds the details of
*> each: its factory method, its object method with the returning item, and its superclass, by which the two objects are kept in
*> one reference to S23CSPA.
*> Fails if the literal is not used and another class or none is found, or if the details of the class are not the ones that
*> were compiled.
IDENTIFICATION DIVISION.
CLASS-ID. S23CSPA INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. WHO.
PROCEDURE DIVISION.
    DISPLAY "FACTORY A".
END METHOD WHO.
END FACTORY.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. NUM.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(2).
PROCEDURE DIVISION RETURNING R.
    MOVE 11 TO R.
END METHOD NUM.
END OBJECT.
END CLASS S23CSPA.
IDENTIFICATION DIVISION.
CLASS-ID. S23CSPB AS "S23CSPX" INHERITS FROM S23CSPA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S23CSPA.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. WHO OVERRIDE.
PROCEDURE DIVISION.
    DISPLAY "FACTORY B".
END METHOD WHO.
END FACTORY.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. NUM OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(2).
PROCEDURE DIVISION RETURNING R.
    MOVE 22 TO R.
END METHOD NUM.
END OBJECT.
END CLASS S23CSPB.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CSPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S23CSPA
    CLASS LOCAL-B AS "S23CSPX".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE S23CSPA.
01 OB USAGE OBJECT REFERENCE LOCAL-B.
01 N PIC 9(2) VALUE 0.
01 E PIC 99B.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE S23CSPA "WHO"
    INVOKE LOCAL-B "WHO"
    INVOKE S23CSPA "NEW" RETURNING O
    INVOKE O "NUM" RETURNING N
    MOVE N TO E
    DISPLAY "OBJECT " E
    INVOKE LOCAL-B "NEW" RETURNING OB
    SET O TO OB
    INVOKE O "NUM" RETURNING N
    MOVE N TO E
    DISPLAY "OBJECT " E
    STOP RUN.
END PROGRAM S23CSPM.
