*>--- conformance-case
*> id: exact_match_dynamic_length
*> rules: [GR-9.3.6-L4.3, 2014-GR-9.3.6-L4.3]
*> accept: {from: 2014}
*> requires: [A.4.5, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 3): "if the parameter or returning item in the invoked
*> method is not an object reference, the corresponding parameter or returning item has the same ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The method MY of XDLE has an elementary item as its first parameter, that of XDLG a group item; the second is PIC X
*> DYNAMIC LENGTH in both. XDLEG inherits XDLE then XDLG. The first argument, a group item passed by content, is an exact
*> match of the group item only. With a second argument described with DYNAMIC LENGTH the method of XDLG is an exact
*> match and is bound (G); with a PIC X(4) item no method is an exact match and the first class of the INHERITS
*> clause, XDLE, is bound (E).
*> Fails if the DYNAMIC LENGTH clause is left out of the comparison: G twice, or E twice.
IDENTIFICATION DIVISION.
CLASS-ID. XDLE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MY.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MY E".
END METHOD MY.
END OBJECT.
END CLASS XDLE.
IDENTIFICATION DIVISION.
CLASS-ID. XDLG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MY.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MY G".
END METHOD MY.
END OBJECT.
END CLASS XDLG.
IDENTIFICATION DIVISION.
CLASS-ID. XDLEG INHERITS FROM XDLE XDLG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XDLE
    CLASS XDLG.
END CLASS XDLEG.
IDENTIFICATION DIVISION.
PROGRAM-ID. XDLM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XDLEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GR.
   05 GR1 PIC X(4) VALUE "GRUP".
01 O USAGE OBJECT REFERENCE XDLEG.
01 D1 PIC X DYNAMIC LENGTH.
01 X4 PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE XDLEG "NEW" RETURNING O
    MOVE "ABCD" TO D1
    INVOKE O "MY" USING BY CONTENT GR BY CONTENT D1
    INVOKE O "MY" USING BY CONTENT GR BY CONTENT X4
    STOP RUN.
END PROGRAM XDLM.
