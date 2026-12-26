*>--- conformance-case
*> id: omitted_argument_is_an_exact_match
*> rules: [GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, match rule 3 b): "if the passed parameter is specified with the OMITTED phrase, shall be
*> specified with the OPTIONAL phrase. No further checking is performed on this parameter and this parameter is
*> considered to match exactly."
*> OMTC inherits M from OMTG, whose first parameter is a group, and then from OMTE, whose first parameter is PIC X(4).
*> The second parameter of each is OPTIONAL. EL, a PIC X(4) item passed by content, is an exact match of the M of OMTE
*> alone and a match of both. The omitted argument is an exact match too, so all parameters of the M of OMTE match
*> exactly and step 2 binds it. OMTD inherits the two classes in the other order, and there GR, a group, is an exact
*> match of the M of OMTG alone.
*> A compiler for which an omitted argument is never an exact match binds, in step 4, the first class of the INHERITS
*> clause: GROUP on the first line and ELEMENTARY on the second.
IDENTIFICATION DIVISION.
CLASS-ID. OMTG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P.
    05 P1 PIC X(4).
01 Q PIC X.
PROCEDURE DIVISION USING P OPTIONAL Q.
    DISPLAY "GROUP " P1.
END METHOD M.
END OBJECT.
END CLASS OMTG.
IDENTIFICATION DIVISION.
CLASS-ID. OMTE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC X.
PROCEDURE DIVISION USING P OPTIONAL Q.
    DISPLAY "ELEMENTARY " P.
END METHOD M.
END OBJECT.
END CLASS OMTE.
IDENTIFICATION DIVISION.
CLASS-ID. OMTC INHERITS FROM OMTG OMTE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OMTG
    CLASS OMTE.
END CLASS OMTC.
IDENTIFICATION DIVISION.
CLASS-ID. OMTD INHERITS FROM OMTE OMTG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OMTE
    CLASS OMTG.
END CLASS OMTD.
IDENTIFICATION DIVISION.
PROGRAM-ID. OMTMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OMTC
    CLASS OMTD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OC USAGE OBJECT REFERENCE OMTC.
01 OD USAGE OBJECT REFERENCE OMTD.
01 EL PIC X(4) VALUE "ELEM".
01 GR.
    05 GR1 PIC X(4) VALUE "GRUP".
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE OMTC "NEW" RETURNING OC
    INVOKE OMTD "NEW" RETURNING OD
    INVOKE OC "M" USING BY CONTENT EL BY REFERENCE OMITTED
    INVOKE OD "M" USING BY CONTENT GR BY REFERENCE OMITTED
    STOP RUN.
END PROGRAM OMTMAIN.
