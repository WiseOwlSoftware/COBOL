*>--- conformance-case
*> id: exact_match_numeric_literal_with_decimal_comma
*> rules: [GR-9.3.6-p8, 2014-GR-9.3.6-p8]
*> accept: {from: 2014}
*> requires: [A.3-23, A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6: "If the literal is a numeric literal: the implied usage is DISPLAY; the implied
*> picture clause consists of the same number of picture symbol characters '9' as there are digits in the literal; the
*> presence or absence of signs is the same; the decimal separator is the same; and the decimal separator is in the same
*> position within the picture character-string as in the literal." Here the decimal separator is the comma.
*> The classes P7D2DE and P7D2DG have a method of the same name. The first parameter is an elementary item in P7D2DE and a
*> group item in P7D2DG, the second is described alike in both. P7D2DEG inherits P7D2DE then P7D2DG. The first argument GR,
*> passed by content, is an exact match of the group item: when the second argument is an exact match too, the method of
*> P7D2DG is an exact match and is bound; when it only matches, no method is an exact match and the first class of the
*> INHERITS clause, P7D2DE, is bound.
*> The second parameter is PIC 9(2)V9(2). 12,34 has that picture: G. 1,234 has the picture 9V9(3), and it is moved with
*> truncation (step 5 of the resolution): E.
*> A compiler that looks for the period only in the literal gives 12,34 no fraction and prints E in the first line; one
*> that leaves out the position of the separator prints G in the second.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2DE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 Q PIC 9(2)V9(2).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MP E".
END METHOD MP.
END OBJECT.
END CLASS P7D2DE.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2DG INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 PT PIC X(4).
01 Q PIC 9(2)V9(2).
PROCEDURE DIVISION USING P Q.
    DISPLAY "MP G".
END METHOD MP.
END OBJECT.
END CLASS P7D2DG.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2DEG INHERITS FROM P7D2DE P7D2DG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2DE
    CLASS P7D2DG.
END CLASS P7D2DEG.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2DP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
REPOSITORY.
    CLASS P7D2DEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GR.
   05 GR1 PIC X(4) VALUE "GRUP".
01 O USAGE OBJECT REFERENCE P7D2DEG.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2DEG "NEW" RETURNING O
    INVOKE O "MP" USING BY CONTENT GR BY CONTENT 12,34
    INVOKE O "MP" USING BY CONTENT GR BY CONTENT 1,234
    STOP RUN.
END PROGRAM P7D2DP.
