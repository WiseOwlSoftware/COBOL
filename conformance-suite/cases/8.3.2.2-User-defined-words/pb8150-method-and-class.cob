*>--- conformance-case
*> id: pb8150-method-and-class
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> A method named like the class that defines it: both a method-name and an object-class-name are externalized.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS X8150C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE X8150C.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE X8150C "NEW" RETURNING O
    INVOKE O "X8150C"
    STOP RUN.
END PROGRAM P8150MC.
IDENTIFICATION DIVISION.
CLASS-ID. X8150C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. X8150C.
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD X8150C.
END OBJECT.
END CLASS X8150C.
