*>--- conformance-case
*> id: literal_by_value_is_not_truncated
*> rules: [GR-9.3.6-L3.5,
*>    2014-GR-9.3.6-L3.5]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, match rule 5 d): "If the sending data item is a literal, the MOVE statement shall not
*> cause truncation."
*> LITVC inherits M(BY VALUE PIC 99) from LITVA and M(BY VALUE PIC 9(4)) from LITVB, in that order. The implied
*> picture of the literal 345 is 999, so step 2 binds neither. In step 4 LITVA is inspected first, but 345 would be
*> truncated in PIC 99, so its M does not match and the one of LITVB is bound. A compiler that leaves the truncation
*> out of the match prints A.
*> N is no literal, so the same value in it, truncated by the MOVE to PIC 99 as well, matches the M of LITVA, which
*> displays A and not its parameter. PIC 9(3) is an exact match of neither. A compiler that asks every argument to fit
*> prints B twice.
*> N3 has the same value and is a data item: the ban on truncation names a literal alone, so the M of LITVA matches in
*> step 4. A compiler that asks for no truncation of any argument prints B a second time.
*> A class that inherits two methods of one name with different method resolution signatures is legal: §2023:11.3.3
*> and §2014:11.3.2 have no rule against it, as §2002:11.2.2 SR7 is one, so the test begins at 2014.
IDENTIFICATION DIVISION.
CLASS-ID. LITVA INHERITS FROM BASE.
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
01 P PIC 99.
PROCEDURE DIVISION USING BY VALUE P.
    DISPLAY "A".
END METHOD M.
END OBJECT.
END CLASS LITVA.
IDENTIFICATION DIVISION.
CLASS-ID. LITVB INHERITS FROM BASE.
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
PROCEDURE DIVISION USING BY VALUE P.
    MOVE P TO E
    DISPLAY "B " E.
END METHOD M.
END OBJECT.
END CLASS LITVB.
IDENTIFICATION DIVISION.
CLASS-ID. LITVC INHERITS FROM LITVA LITVB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS LITVA
    CLASS LITVB.
END CLASS LITVC.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITVP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS LITVC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE LITVC.
01 N PIC 9(3) VALUE 345.
01 N3 PIC 9(3) VALUE 345.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE LITVC "NEW" RETURNING O
    INVOKE O "M" USING BY VALUE 345
    INVOKE O "M" USING BY VALUE N
    INVOKE O "M" USING BY VALUE N3
    STOP RUN.
END PROGRAM LITVP.
