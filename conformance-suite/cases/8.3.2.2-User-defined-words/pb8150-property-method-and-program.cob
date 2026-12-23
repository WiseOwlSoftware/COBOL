*>--- conformance-case
*> id: pb8150-property-method-and-program
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> METHOD-ID GET PROPERTY X8150J declares the property-name X8150J, which is externalized; here an outermost program has the name.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. X8150J.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P"
    STOP RUN.
END PROGRAM X8150J.
IDENTIFICATION DIVISION.
CLASS-ID. C8150J INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GET PROPERTY X8150J.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
    MOVE "G" TO R
    GOBACK.
END METHOD.
END OBJECT.
END CLASS C8150J.
