*>--- conformance-case
*> id: implements_weakly_typed_group_for_an_alphanumeric_item
*> rules: [2002-GR-9.3.7.1.2-p2, 2014-GR-9.3.8.1.2-p2, GR-9.3.8.2.3-p3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:9.3.8.2.3 (§2014:9.3.8.1.2, §2002:9.3.7.1.2): "An alphanumeric group item that is not strongly typed is, for
*> the purpose of conformance checking, considered to be equivalent to an elementary alphanumeric data item of the same
*> length." The parameter of the class has a TYPE clause whose type declaration has no STRONG phrase, so the group, of
*> 2 and 4 character positions, is not strongly typed; that of the prototype is PIC X(6).
*> The argument is a group, as the parameter of the class is.
*> Fails if every group described with a type-name is taken for strongly typed, and the class is refused.
IDENTIFICATION DIVISION.
INTERFACE-ID. WKTYPI.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(6).
PROCEDURE DIVISION USING BY REFERENCE P.
END METHOD M.
END INTERFACE WKTYPI.
IDENTIFICATION DIVISION.
CLASS-ID. WKTYPC INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE WKTYPI.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS WKTYPI.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 WT TYPEDEF.
   05 WT-A PIC X(2).
   05 WT-B PIC X(4).
01 P TYPE WT.
PROCEDURE DIVISION USING BY REFERENCE P.
    DISPLAY WT-A OF P "/" WT-B OF P.
END METHOD M.
END OBJECT.
END CLASS WKTYPC.
IDENTIFICATION DIVISION.
PROGRAM-ID. WKTYPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS WKTYPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE WKTYPC.
01 W.
   05 W1 PIC X(6) VALUE "ABCDEF".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE WKTYPC "NEW" RETURNING O
    INVOKE O "M" USING BY REFERENCE W
    STOP RUN.
END PROGRAM WKTYPM.
