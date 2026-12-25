*>--- conformance-case
*> id: methods_of_one_name_with_different_parameters
*> rules: [SR-8.4.6.5-p2, 2014-SR-8.4.5.4-p2]
*> accept: {from: 2014}
*> requires: [A.3-45, A.4.10]
*> source-format: free
*>---
*> §2023:8.4.6.5 p2: "The methods declared in an object class definition
*> shall have unique method resolution signatures within that object
*> class definition." §2014:8.4.5.4 p2 says the same of a class
*> definition. The signature consists of the method name and "A
*> description of each parameter, and of the returning item"
*> (§2023:9.3.5.3, §2014:9.3.5.2), so three methods SHOW of one class
*> are unique: one with a numeric parameter, one with an alphanumeric
*> parameter, one with both.
*> Each argument is passed by reference and has the description of the
*> formal parameter of one method alone, which is the one invoked.
*> Fails if a compiler asks for unique method-names, as COBOL 2002 does,
*> or compares only the number or only the type of the parameters.
*> Two methods of one name in a class are parametric polymorphism, which
*> is optional (§2023:A.4.10 item 3, §2014:A.4.9 item 3), and the
*> algorithm of the resolution is processor-dependent (§2023:A.3 item
*> 45, §2014:A.3 item 39).
IDENTIFICATION DIVISION.
CLASS-ID. SIGTHREE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
PROCEDURE DIVISION USING P.
    DISPLAY "NUMERIC".
END METHOD SHOW.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
    DISPLAY "ALPHANUMERIC".
END METHOD SHOW.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
01 Q PIC X(4).
PROCEDURE DIVISION USING P Q.
    DISPLAY "BOTH".
END METHOD SHOW.
END OBJECT.
END CLASS SIGTHREE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SIGTHREEM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS SIGTHREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE SIGTHREE.
01 N PIC 9(4) VALUE 1234.
01 X PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE SIGTHREE "NEW" RETURNING O
    INVOKE O "SHOW" USING N X
    INVOKE O "SHOW" USING X
    INVOKE O "SHOW" USING N
    STOP RUN.
END PROGRAM SIGTHREEM.
