*>--- conformance-case
*> id: exact_match_returning_item
*> rules: [GR-9.3.6-L4.3, 2014-GR-9.3.6-L4.3]
*> accept: {from: 2014}
*> requires: [A.3-45, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 3): "if the parameter or returning item in the invoked
*> method is not an object reference, the corresponding parameter or returning item has the same ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The returning item decides only between methods of one class that match with the same number of exact parameters:
*> "preference is given ... second to those methods where the returning item is an exact match". "A method invocation is
*> considered to match exactly if all parameters match exactly", so it never decides between two classes.
*> XRTW has two methods MR with the same parameter, which return PIC X(4) and PIC X(6). The value of each could be moved
*> to W4 and to W6, so both methods match. The PICTURE clause is the same for W4 with the first only and for W6 with the
*> second only: each is bound for its own item. A compiler that leaves the returning item out of the comparison, or
*> compares its class and category only, takes the first method defined twice.
*> Two methods of one name in a class are parametric polymorphism, which is optional (§2023:A.4.10 item 3, §2014:A.4.9
*> item 3), and the algorithm of the resolution is processor-dependent (§2023:A.3 item 45, §2014:A.3 item 39).
IDENTIFICATION DIVISION.
CLASS-ID. XRTW INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 R PIC X(4).
PROCEDURE DIVISION USING P RETURNING R.
    DISPLAY "MR FOUR"
    MOVE "RETURN" TO R.
END METHOD MR.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 R PIC X(6).
PROCEDURE DIVISION USING P RETURNING R.
    DISPLAY "MR SIX"
    MOVE "RETURN" TO R.
END METHOD MR.
END OBJECT.
END CLASS XRTW.
IDENTIFICATION DIVISION.
PROGRAM-ID. XRTM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XRTW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE XRTW.
01 A PIC X(4) VALUE "ABCD".
01 W4 PIC X(4) VALUE SPACES.
01 W6 PIC X(6) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE XRTW "NEW" RETURNING O
    INVOKE O "MR" USING BY CONTENT A RETURNING W4
    DISPLAY "[" W4 "]"
    INVOKE O "MR" USING BY CONTENT A RETURNING W6
    DISPLAY "[" W6 "]"
    STOP RUN.
END PROGRAM XRTM.
