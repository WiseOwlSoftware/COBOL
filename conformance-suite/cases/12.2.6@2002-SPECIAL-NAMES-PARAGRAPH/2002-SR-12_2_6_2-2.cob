*>--- conformance-case
*> id: 2002-SR-12_2_6_2-2
*> rules: [2002-SR-12.2.6.2-2]
*> accept: [2002]
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR2: "In a factory definition or instance definition, the only clauses that may be specified are the
*> CURSOR and CRT STATUS clauses." The legal side: the SPECIAL-NAMES paragraph of an instance definition has both
*> clauses, and a method shows that the two items keep their initial values, since no ACCEPT is executed. A compiler
*> that refuses either clause there fails. The test 2002-SR-12_2_6_2-2-2 holds the refusal of another clause.
*> The later formats have the two clauses in the other order (§2014:12.3.6.1), so the program is for 2002 alone.
IDENTIFICATION DIVISION.
CLASS-ID. CRTCLS INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS
    CRT STATUS IS CRT-ST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6) VALUE 1205.
01  CRT-ST  PIC X(4) VALUE "ABCD".
01  CUR-TXT PIC X(6).
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOWIT.
PROCEDURE DIVISION.
    MOVE CUR-POS TO CUR-TXT
    DISPLAY "[" CUR-TXT "][" CRT-ST "]"
    EXIT METHOD.
END METHOD SHOWIT.
END OBJECT.
END CLASS CRTCLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. OBJSN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS CRTCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  OBJ USAGE OBJECT REFERENCE CRTCLS.
PROCEDURE DIVISION.
    INVOKE CRTCLS "NEW" RETURNING OBJ
    INVOKE OBJ "SHOWIT"
    STOP RUN.
END PROGRAM OBJSN.
