*>--- conformance-case
*> id: returning_item_decides_between_two_methods_of_a_class
*> rules: [GR-9.3.6-L4.1, 2014-GR-9.3.6-L4.1, GR-9.3.6-L4.2, 2014-GR-9.3.6-L4.2]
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
*> The two methods MO return an object of RETTWOK3 and one of its superclass RETTWOK2. A reference of RETTWOK2 may be
*> set to either, so both match, and the exact match is the item "described with the same object-class-name": the
*> second. A compiler that applies the rules of object references to parameters only prints SUBCLASS.
*> Two methods of one name in a class are parametric polymorphism, which is optional (§2023:A.4.10 item 3, §2014:A.4.9
*> item 3), and the algorithm of the resolution is processor-dependent (§2023:A.3 item 45, §2014:A.3 item 39).
IDENTIFICATION DIVISION.
CLASS-ID. RETTWOK2 INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS RETTWOK2.
IDENTIFICATION DIVISION.
CLASS-ID. RETTWOK3 INHERITS FROM RETTWOK2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RETTWOK2.
END CLASS RETTWOK3.
IDENTIFICATION DIVISION.
CLASS-ID. RETTWO INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS RETTWOK2
    CLASS RETTWOK3.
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
METHOD-ID. MO.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE RETTWOK3.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "SUBCLASS"
    SET R TO NULL.
END METHOD MO.
METHOD-ID. MO.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE RETTWOK2.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "SAME CLASS"
    SET R TO NULL.
END METHOD MO.
END OBJECT.
END CLASS RETTWO.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RETTWO
    CLASS RETTWOK2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE RETTWO.
01 X PIC X(4).
01 N PIC 9(4).
01 V2 USAGE OBJECT REFERENCE RETTWOK2.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE RETTWO "New" RETURNING O
    INVOKE O "M" RETURNING N
    INVOKE O "M" RETURNING X
    INVOKE O "MO" RETURNING V2
    STOP RUN.
END PROGRAM RETM.
