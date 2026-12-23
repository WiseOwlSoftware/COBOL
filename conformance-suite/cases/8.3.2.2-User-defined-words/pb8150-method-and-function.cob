*>--- conformance-case
*> id: pb8150-method-and-function
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> A method and a user-defined function of one name: a method-name and a user-function-name are both externalized.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8150D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8150D.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE C8150D "NEW" RETURNING O
    INVOKE O "X8150D"
    STOP RUN.
END PROGRAM P8150MD.
IDENTIFICATION DIVISION.
CLASS-ID. C8150D INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. X8150D.
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD X8150D.
END OBJECT.
END CLASS C8150D.
IDENTIFICATION DIVISION.
FUNCTION-ID. X8150D.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
    MOVE 1 TO R
    GOBACK.
END FUNCTION X8150D.
