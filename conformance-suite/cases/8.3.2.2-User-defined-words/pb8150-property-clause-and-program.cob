*>--- conformance-case
*> id: pb8150-property-clause-and-program
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> The PROPERTY clause makes the data-name a property-name, which is externalized; here an outermost program has the name.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. X8150I.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P"
    STOP RUN.
END PROGRAM X8150I.
IDENTIFICATION DIVISION.
CLASS-ID. C8150I INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X8150I PIC X VALUE "V" PROPERTY.
PROCEDURE DIVISION.
END OBJECT.
END CLASS C8150I.
