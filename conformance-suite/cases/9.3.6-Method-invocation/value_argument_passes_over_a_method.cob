*>--- conformance-case
*> id: value_argument_passes_over_a_method
*> rules: [GR-9.3.6-L3.5, 2014-GR-9.3.6-L3.5]
*> accept: {from: 2014}
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, matching rule 5: "For each parameter that is passed by value there shall be a
*> corresponding parameter in the invoked method that:" a) "is specified with the BY VALUE phrase", and d) not of class
*> index, object, or pointer, "may be a receiving data item in a MOVE statement with the parameter of the invocation as a
*> sending data item".
*> VPOC inherits MR and MP from VPOA and from VPOB, in that order. No method is an exact match, so the search upward for
*> a method that matches, in the order of the INHERITS clause, decides.
*> MR: N is PIC 9(4). The parameter is BY REFERENCE PIC 9(5) in VPOA and BY VALUE PIC 9(6) in VPOB; a MOVE could store N
*> in each, and only the phrase makes the first MR no match.
*> MP: the second argument, PT, is a pointer. The second parameter is numeric in VPOA and a pointer in VPOB. The class of
*> an operand of MOVE may not be pointer (§2023:14.9.25.3 SR1, §2014:14.9.24.2 SR1), so the first MP does not match. The
*> first argument is PIC 9(3) and the first parameter PIC 9(4), so the second MP is no exact match either.
*> Fails if the search compares the descriptions and not the phrase (MR), or if every argument passed by value matches a
*> numeric parameter (MP): a FIRST line.
IDENTIFICATION DIVISION.
CLASS-ID. VPOA INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(5).
PROCEDURE DIVISION USING BY REFERENCE P.
    DISPLAY "MR OF THE FIRST SUPERCLASS".
END METHOD MR.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
01 Q PIC 9(8).
PROCEDURE DIVISION USING BY VALUE P Q.
    DISPLAY "MP OF THE FIRST SUPERCLASS".
END METHOD MP.
END OBJECT.
END CLASS VPOA.
IDENTIFICATION DIVISION.
CLASS-ID. VPOB INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(6).
PROCEDURE DIVISION USING BY VALUE P.
    DISPLAY "MR OF THE SECOND SUPERCLASS".
END METHOD MR.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
01 Q USAGE POINTER.
PROCEDURE DIVISION USING BY VALUE P Q.
    DISPLAY "MP OF THE SECOND SUPERCLASS".
END METHOD MP.
END OBJECT.
END CLASS VPOB.
IDENTIFICATION DIVISION.
CLASS-ID. VPOC INHERITS FROM VPOA VPOB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS VPOA
    CLASS VPOB.
END CLASS VPOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. VPOM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS VPOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE VPOC.
01 N PIC 9(4) VALUE 7.
01 N3 PIC 9(3) VALUE 7.
01 PT USAGE POINTER.
PROCEDURE DIVISION.
MAIN-PARA.
    SET PT TO NULL
    INVOKE VPOC "NEW" RETURNING O
    INVOKE O "MR" USING BY VALUE N
    INVOKE O "MP" USING BY VALUE N3 BY VALUE PT
    STOP RUN.
END PROGRAM VPOM.
