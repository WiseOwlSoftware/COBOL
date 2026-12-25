*>--- conformance-case
*> id: inherited_methods_of_two_signatures
*> rules: [GR-9.3.6-L2.2, 2014-GR-9.3.6-L2.2]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, step 2: "each inherited class upward in the hierarchy of inheritance is inspected in
*> the order in which the hierarchy is specified in the INHERITS clause until either a method with the method-name
*> specified in the invocation is defined in the inspected class and is an exact match". TWOSIGC inherits M(PIC X(4))
*> from TWOSIGA and M(PIC 9(4)) from TWOSIGB. X is an exact match of the first and N of the second.
*> A class that inherits two methods of one name with different method resolution signatures is legal: §2023:11.3.3
*> and §2014:11.3.2 have no rule against it, as §2002:11.2.2 SR7 is one, so the test begins at 2014. The interface of
*> TWOSIGC has, for each method of each superclass, a method that conforms to it (§2023:9.3.8.2.3, §2014:9.3.8.1.2).
IDENTIFICATION DIVISION.
CLASS-ID. TWOSIGA INHERITS FROM BASE.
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
PROCEDURE DIVISION USING P.
    DISPLAY "A " P.
END METHOD M.
END OBJECT.
END CLASS TWOSIGA.
IDENTIFICATION DIVISION.
CLASS-ID. TWOSIGB INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 E PIC X(4).
LINKAGE SECTION.
01 P PIC 9(4).
PROCEDURE DIVISION USING P.
    MOVE P TO E
    DISPLAY "B " E.
END METHOD M.
END OBJECT.
END CLASS TWOSIGB.
IDENTIFICATION DIVISION.
CLASS-ID. TWOSIGC INHERITS FROM TWOSIGA TWOSIGB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TWOSIGA
    CLASS TWOSIGB.
END CLASS TWOSIGC.
IDENTIFICATION DIVISION.
PROGRAM-ID. TWOSIGP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TWOSIGC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE TWOSIGC.
01 X PIC X(4) VALUE "ABCD".
01 N PIC 9(4) VALUE 1234.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE TWOSIGC "NEW" RETURNING O
    INVOKE O "M" USING X
    INVOKE O "M" USING N
    STOP RUN.
END PROGRAM TWOSIGP.
