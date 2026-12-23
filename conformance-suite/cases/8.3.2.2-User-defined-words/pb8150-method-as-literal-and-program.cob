*>--- conformance-case
*> id: pb8150-method-as-literal-and-program
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> The AS literal is the externalized name (§2023:11.7.4 GR1b), and the names compare without regard to case (DOC-A.1-68):
*> METHOD-ID DO-IT AS "x8150b" and PROGRAM-ID X8150B externalize one name.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8150B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8150B.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE C8150B "NEW" RETURNING O
    INVOKE O "X8150B"
    STOP RUN.
END PROGRAM P8150MB.
IDENTIFICATION DIVISION.
CLASS-ID. C8150B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. DO-IT AS "x8150B".
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD DO-IT.
END OBJECT.
END CLASS C8150B.
IDENTIFICATION DIVISION.
PROGRAM-ID. X8150B.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P"
    STOP RUN.
END PROGRAM X8150B.
