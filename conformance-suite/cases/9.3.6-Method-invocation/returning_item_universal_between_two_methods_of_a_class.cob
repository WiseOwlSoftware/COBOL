*>--- conformance-case
*> id: returning_item_universal_between_two_methods_of_a_class
*> rules: [GR-9.3.6-L4.2, 2014-GR-9.3.6-L4.2]
*> accept: {from: 2014}
*> requires: [A.3-45, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, the criteria of an exact match, 2): "if the parameter or returning item in the invoked
*> method is an object reference, the corresponding parameter or returning item shall follow these rules": a) for a
*> universal one it is a universal object reference, and c) for one described with a class-name it is "described with the
*> same class-name". Of two methods of a class that match, preference is given "second to those methods where the
*> returning item is an exact match, and then to the first method defined".
*> RETKND has two methods M without parameters: the first returns a reference of class RETKNX and the second a universal
*> reference. U, the universal returning item, could be set from either, and only the second is an exact match, so
*> UNIVERSAL. K, a reference of class RETKNX, is an exact match of the first: CLASS.
*> Two methods of one name in a class are parametric polymorphism, which is optional (§2023:A.4.10 item 3, §2014:A.4.9
*> item 3), and the algorithm of the resolution is processor-dependent (§2023:A.3 item 45, §2014:A.3 item 39).
*> A compiler that asks for the kind of object reference of parameters only takes both as exact for U and prints CLASS.
IDENTIFICATION DIVISION.
CLASS-ID. RETKNX INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS RETKNX.
IDENTIFICATION DIVISION.
CLASS-ID. RETKND INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS RETKNX.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE RETKNX.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "CLASS"
    SET R TO NULL.
END METHOD M.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "UNIVERSAL"
    SET R TO NULL.
END METHOD M.
END OBJECT.
END CLASS RETKND.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETKNP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RETKNX
    CLASS RETKND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE RETKND.
01 U USAGE OBJECT REFERENCE.
01 K USAGE OBJECT REFERENCE RETKNX.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE RETKND "NEW" RETURNING O
    INVOKE O "M" RETURNING U
    INVOKE O "M" RETURNING K
    STOP RUN.
END PROGRAM RETKNP.
