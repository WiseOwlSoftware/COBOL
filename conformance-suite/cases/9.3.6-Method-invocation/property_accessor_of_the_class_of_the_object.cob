*>--- conformance-case
*> id: property_accessor_of_the_class_of_the_object
*> rules: [GR-9.3.6-L2.2, GR-9.3.6-p1, GR-8.4.3.9.4-1, GR-8.4.3.9.4-2, GR-8.4.3.9.4-3, 2014-GR-9.3.6-L2.2, 2014-GR-9.3.6-p1, 2014-GR-8.4.2.9.3-1, 2014-GR-8.4.2.9.3-2, 2014-GR-8.4.2.9.3-3]
*> accept: {from: 2014}
*> requires: [A.4.10, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9754. OPAA has the property PV as PIC 9(4), OPAB as PIC 9(6). OPABA inherits OPAB and then OPAA, OPAAB the reverse, and neither has accessors of its own.
*> - §2023:9.3.6 and §2014:9.3.6 make "a reference to an object property" one of the three ways to invoke a method, and use "the class of the actual object referenced at runtime".
*> - §2023:8.4.3.9.4 GR1: "The value of the property is determined as though the associated get property method were invoked, in accordance with the rules of the INVOKE statement, and the
*>   returned value placed in temp-1", which has the description of the get method that describes the property: that of the class of the reference. A get method has no parameter, so
*>   each that matches is an exact match and the first in the order of the INHERITS clause is bound: that of OPAB on an OPABA object, also through a reference to OPAA. Its 234567 is placed in
*>   temp-1, PIC 9(4), as 4567 (match rule 7).
*> - GR2: the set method is invoked with the content of temp-2, whose description is that of the parameter of the same class. It is an exact match of the set method of that class alone,
*>   which step 2 finds after the other: SET OPAA through the reference to OPAA, SET OPAB through that to OPAB.
*> - GR3: ADD 1 gets the value by GR1 and sets it by GR2: 4567 + 1.
*> A compiler that takes the accessors of the class of the reference runs GET OPAA on the OPABA object.
IDENTIFICATION DIVISION.
CLASS-ID. OPAA INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GET PROPERTY PV.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(4).
PROCEDURE DIVISION RETURNING R.
    DISPLAY "GET OPAA"
    MOVE 1111 TO R.
END METHOD.
METHOD-ID. SET PROPERTY PV.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
PROCEDURE DIVISION USING P.
    DISPLAY "SET OPAA " P (1:4).
END METHOD.
END OBJECT.
END CLASS OPAA.
IDENTIFICATION DIVISION.
CLASS-ID. OPAB INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GET PROPERTY PV.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(6).
PROCEDURE DIVISION RETURNING R.
    DISPLAY "GET OPAB"
    MOVE 234567 TO R.
END METHOD.
METHOD-ID. SET PROPERTY PV.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(6).
PROCEDURE DIVISION USING P.
    DISPLAY "SET OPAB " P (1:6).
END METHOD.
END OBJECT.
END CLASS OPAB.
IDENTIFICATION DIVISION.
CLASS-ID. OPABA INHERITS FROM OPAB OPAA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OPAB
    CLASS OPAA
    PROPERTY PV.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. VIASELF.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 9(6).
PROCEDURE DIVISION USING N.
    MOVE PV OF SELF TO N.
END METHOD VIASELF.
END OBJECT.
END CLASS OPABA.
IDENTIFICATION DIVISION.
CLASS-ID. OPAAB INHERITS FROM OPAA OPAB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OPAA
    CLASS OPAB.
END CLASS OPAAB.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPAMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OPAA
    CLASS OPAB
    CLASS OPABA
    CLASS OPAAB
    PROPERTY PV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O-A USAGE OBJECT REFERENCE OPAA.
01 O-B USAGE OBJECT REFERENCE OPAB.
01 O-BA USAGE OBJECT REFERENCE OPABA.
01 N PIC 9(6).
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE OPAA "NEW" RETURNING O-A
    DISPLAY "OPAA"
    MOVE PV OF O-A TO N
    DISPLAY N (1:6)
    MOVE 5 TO PV OF O-A
    INVOKE OPABA "NEW" RETURNING O-BA
    DISPLAY "OPABA"
    MOVE PV OF O-BA TO N
    DISPLAY N (1:6)
    INVOKE O-BA "VIASELF" USING N
    DISPLAY N (1:6)
    DISPLAY "OPABA AS OPAA"
    SET O-A TO O-BA
    MOVE PV OF O-A TO N
    DISPLAY N (1:6)
    MOVE 6 TO PV OF O-A
    ADD 1 TO PV OF O-A
    DISPLAY "OPAAB AS OPAB"
    INVOKE OPAAB "NEW" RETURNING O-B
    MOVE PV OF O-B TO N
    DISPLAY N (1:6)
    MOVE 7 TO PV OF O-B
    STOP RUN.
END PROGRAM OPAMAIN.
