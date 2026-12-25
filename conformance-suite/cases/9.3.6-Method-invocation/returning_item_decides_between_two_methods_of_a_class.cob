*>--- conformance-case
*> id: returning_item_decides_between_two_methods_of_a_class
*> rules: [GR-9.3.6-L4.1, 2014-GR-9.3.6-L4.1]
*> accept: {from: 2014}
*> requires: [A.3-45, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6: of two methods of a class that match with the same number of exact parameters,
*> "preference is given first to the methods with the least number of exact matches due to omitted optional
*> parameters, second to those methods where the returning item is an exact match", and an exact match is of "the same
*> class and category".
*> RETTWO has two methods M without parameters, which return PIC X(4) and PIC 9(4). Each of the two values could be
*> moved to N and to X, so both methods match, and the category of the returning item decides. A compiler that takes
*> the first method defined prints ALPHANUMERIC twice.
*> Two methods of one name in a class are parametric polymorphism, which is optional (§2023:A.4.10 item 3, §2014:A.4.9
*> item 3), and the algorithm of the resolution is processor-dependent (§2023:A.3 item 45, §2014:A.3 item 39).
IDENTIFICATION DIVISION.
CLASS-ID. RETTWO INHERITS FROM BASE.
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
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
    DISPLAY "ALPHANUMERIC"
    MOVE 1234 TO R.
END METHOD M.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(4).
PROCEDURE DIVISION RETURNING R.
    DISPLAY "NUMERIC"
    MOVE 1234 TO R.
END METHOD M.
END OBJECT.
END CLASS RETTWO.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RETTWO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE RETTWO.
01 X PIC X(4).
01 N PIC 9(4).
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE RETTWO "New" RETURNING O
    INVOKE O "M" RETURNING N
    INVOKE O "M" RETURNING X
    STOP RUN.
END PROGRAM RETM.
