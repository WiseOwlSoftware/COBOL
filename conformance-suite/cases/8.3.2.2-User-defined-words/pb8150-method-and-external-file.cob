*>--- conformance-case
*> id: pb8150-method-and-external-file
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> A method and a file described with the EXTERNAL attribute, item 2 of the list.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8150H.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT X8150H ASSIGN TO "x.dat".
DATA DIVISION.
FILE SECTION.
FD X8150H IS EXTERNAL.
01 X8150H-R PIC X.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8150H.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE C8150H "NEW" RETURNING O
    INVOKE O "X8150H"
    STOP RUN.
END PROGRAM P8150MH.
IDENTIFICATION DIVISION.
CLASS-ID. C8150H INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. X8150H.
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD X8150H.
END OBJECT.
END CLASS C8150H.
