*>--- conformance-case
*> id: exact_match_description_of_a_numeric_literal
*> rules: [GR-9.3.6-p8, 2014-GR-9.3.6-p8]
*> accept: {from: 2014}
*> requires: [A.3-23, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6: "If the literal is a numeric literal: the implied usage is DISPLAY; the implied
*> picture clause consists of the same number of picture symbol characters '9' as there are digits in the literal; the
*> presence or absence of signs is the same; ... and the decimal separator is in the same position within the picture
*> character-string as in the literal."
*> The classes XLIE and XLIG have methods of the same names. The first parameter is an elementary item in XLIE and a
*> group item in XLIG, the second is described alike in both. XLIEG inherits XLIE then XLIG. The first argument GR,
*> passed by content, is an exact match of the group item: when the second argument is an exact match too, the method
*> of XLIG is an exact match and is bound; when it only matches, no method is an exact match and the first class of
*> the INHERITS clause, XLIE, is bound.
*> MD: the second parameter is PIC 9(4). 1234 has the implied picture 9(4), 123 the picture 9(3). MS: it is PIC S9(3).
*> +123 has a sign, 123 has none. MP: it is PIC 9(2)V9(2). 12.34 has that picture, 1.234 the picture 9V9(3), and it is
*> moved with truncation (step 5 of the resolution). MU: it is PIC 9(4) of usage PACKED-DECIMAL, and 1234 has the implied
*> usage DISPLAY: no exact match. A compiler that gives a numeric literal no picture prints E in
*> each first line; one that leaves out a property prints G in the second line of its method.
IDENTIFICATION DIVISION.
CLASS-ID. XLIE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MD.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC 9(4).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MD E".
END METHOD MD.
METHOD-ID. MS.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC S9(3).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MS E".
END METHOD MS.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC 9(2)V9(2).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MP E".
END METHOD MP.
IDENTIFICATION DIVISION.
METHOD-ID. MU.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC 9(4) USAGE PACKED-DECIMAL.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MU E".
END METHOD MU.
END OBJECT.
END CLASS XLIE.
IDENTIFICATION DIVISION.
CLASS-ID. XLIG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MD.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC 9(4).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MD G".
END METHOD MD.
METHOD-ID. MS.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC S9(3).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MS G".
END METHOD MS.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC 9(2)V9(2).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MP G".
END METHOD MP.
IDENTIFICATION DIVISION.
METHOD-ID. MU.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC 9(4) USAGE PACKED-DECIMAL.
PROCEDURE DIVISION USING P Q.
    DISPLAY "MU G".
END METHOD MU.
END OBJECT.
END CLASS XLIG.
IDENTIFICATION DIVISION.
CLASS-ID. XLIEG INHERITS FROM XLIE XLIG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XLIE
    CLASS XLIG.
END CLASS XLIEG.
IDENTIFICATION DIVISION.
PROGRAM-ID. XLIP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS XLIEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GR.
   05 GR1 PIC X(4) VALUE "GRUP".
01 O USAGE OBJECT REFERENCE XLIEG.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE XLIEG "NEW" RETURNING O
    INVOKE O "MD" USING BY CONTENT GR BY CONTENT 1234
    INVOKE O "MD" USING BY CONTENT GR BY CONTENT 123
    INVOKE O "MS" USING BY CONTENT GR BY CONTENT +123
    INVOKE O "MS" USING BY CONTENT GR BY CONTENT 123
    INVOKE O "MP" USING BY CONTENT GR BY CONTENT 12.34
    INVOKE O "MP" USING BY CONTENT GR BY CONTENT 1.234
    INVOKE O "MU" USING BY CONTENT GR BY CONTENT 1234
    STOP RUN.
END PROGRAM XLIP.
