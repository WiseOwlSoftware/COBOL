*>--- conformance-case
*> id: literal_by_content_is_not_truncated
*> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, match rule 4 d): "If the sending data item is a literal, the MOVE statement shall not
*> cause truncation."
*> LITCC inherits M(PIC X(4)) from LITCA and M(PIC X(8)) from LITCB, in that order. The literal has seven
*> characters, so it is an exact match of neither and step 2 binds neither. In step 4 LITCA is inspected first, but
*> "ABCDEFG" would be truncated in PIC X(4), so its M does not match and the one of LITCB is bound: P holds the seven
*> characters and a space. A compiler that leaves the
*> truncation out of the match binds the M of LITCA and prints A ABCD.
*> W7 has the same seven characters, and is a data item: the ban on truncation names a literal alone, so the M of LITCA
*> matches in step 4 and P holds ABCD. A compiler that asks for no truncation of any argument prints B a second time.
*> A class that inherits two methods of one name with different method resolution signatures is legal: §2023:11.3.3
*> and §2014:11.3.2 have no rule against it, as §2002:11.2.2 SR7 is one, so the test begins at 2014.
IDENTIFICATION DIVISION.
CLASS-ID. LITCA INHERITS FROM BASE.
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
END CLASS LITCA.
IDENTIFICATION DIVISION.
CLASS-ID. LITCB INHERITS FROM BASE.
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
01 P PIC X(8).
PROCEDURE DIVISION USING P.
    DISPLAY "B " P.
END METHOD M.
END OBJECT.
END CLASS LITCB.
IDENTIFICATION DIVISION.
CLASS-ID. LITCC INHERITS FROM LITCA LITCB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS LITCA
    CLASS LITCB.
END CLASS LITCC.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITCP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS LITCC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE LITCC.
01 W7 PIC X(7) VALUE "ABCDEFG".
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE LITCC "NEW" RETURNING O
    INVOKE O "M" USING BY CONTENT "ABCDEFG"
    INVOKE O "M" USING BY CONTENT W7
    STOP RUN.
END PROGRAM LITCP.
