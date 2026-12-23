*>--- conformance-case
*> id: pb8150-property-and-method
*> rules: [GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-p10]
*> source-format: free
*>---
*> kb/Work PB8150. §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> A property of one class and a method of another have one name: the exception for method-names and property-names is in the
*> second sentence ("when two or more source elements identify something with the same externalized name, they refer to the same
*> instance"), so two methods may share a name, and a method and a property, two kinds of entity, may not.
*> COBOL2213. The control, in which every name identifies one kind of entity, is pb8150_externalized_names_of_one_kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8150MK.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P"
    STOP RUN.
END PROGRAM P8150MK.
IDENTIFICATION DIVISION.
CLASS-ID. C8150K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GET PROPERTY X8150K.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
    MOVE "G" TO R
    GOBACK.
END METHOD.
END OBJECT.
END CLASS C8150K.
IDENTIFICATION DIVISION.
CLASS-ID. D8150K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. X8150K.
PROCEDURE DIVISION.
    DISPLAY "M"
    GOBACK.
END METHOD X8150K.
END OBJECT.
END CLASS D8150K.
