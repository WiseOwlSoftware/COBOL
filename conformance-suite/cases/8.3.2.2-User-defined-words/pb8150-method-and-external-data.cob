*>--- conformance-case
*> id: pb8150-method-and-external-data
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> A method and a data item described with the EXTERNAL attribute, item 2 of the list.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8150G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X8150G PIC X EXTERNAL.
01 O USAGE OBJECT REFERENCE C8150G.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE C8150G "NEW" RETURNING O
    INVOKE O "X8150G"
    STOP RUN.
END PROGRAM P8150MG.
IDENTIFICATION DIVISION.
CLASS-ID. C8150G INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. X8150G.
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD X8150G.
END OBJECT.
END CLASS C8150G.
