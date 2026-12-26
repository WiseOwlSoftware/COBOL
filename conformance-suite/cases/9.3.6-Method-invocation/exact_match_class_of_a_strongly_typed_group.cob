*>--- conformance-case
*> id: exact_match_class_of_a_strongly_typed_group
*> rules: [GR-9.3.6-L4.1, 2014-GR-9.3.6-L4.1]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 1): "the parameter or returning item in the invocation
*> and the corresponding parameter or returning item in the invoked method are the same class and category".
*> "Both the class and the category of a strongly-typed group item are the type-name specified in the TYPE clause"
*> (§2023:8.5.2.1). XSTC inherits M from XSTA, whose parameter is an alphanumeric group of one PIC X(4) item, and from
*> XSTB, whose parameter is of the strong type T, a group of the same item. No clause that criterion 3 names tells the
*> two parameters apart.
*> S is of type T. A MOVE could store it in both (a type-name is a valid sending category for every receiving item,
*> §2023:14.9.25.3, Table 16), so both methods match; only that of XSTB is an exact match, which the search takes before
*> the first that merely matches. G is an alphanumeric group: an exact match of the method of XSTA.
*> Fails if an exact match compares the clauses and never the class: S binds the method of the first superclass.
IDENTIFICATION DIVISION.
CLASS-ID. XSTA INHERITS FROM BASE.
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
PROCEDURE DIVISION USING P.
    DISPLAY "PLAIN GROUP".
END METHOD M.
END OBJECT.
END CLASS XSTA.
IDENTIFICATION DIVISION.
CLASS-ID. XSTB INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T IS TYPEDEF STRONG.
   05 T1 PIC X(4).
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P TYPE T.
PROCEDURE DIVISION USING P.
    DISPLAY "STRONG TYPE".
END METHOD M.
END OBJECT.
END CLASS XSTB.
IDENTIFICATION DIVISION.
CLASS-ID. XSTC INHERITS FROM XSTA XSTB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XSTA
    CLASS XSTB.
END CLASS XSTC.
IDENTIFICATION DIVISION.
PROGRAM-ID. XSTM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XSTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T IS TYPEDEF STRONG.
   05 T1 PIC X(4).
01 O USAGE OBJECT REFERENCE XSTC.
01 S TYPE T.
01 G.
   05 G1 PIC X(4) VALUE "PLAN".
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "STRG" TO T1 OF S
    INVOKE XSTC "NEW" RETURNING O
    INVOKE O "M" USING BY CONTENT S
    INVOKE O "M" USING BY CONTENT G
    STOP RUN.
END PROGRAM XSTM.
