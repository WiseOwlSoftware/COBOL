*>--- conformance-case
*> id: one-external-name-for-a-class-and-a-property
*> rules: [GR-8.3.2.2-L2.1, GR-8.3.2.2-p10, 2014-GR-8.3.1.1.1-p10, 2002-GR-8.3.1.1.1-p10]
*> flag: {kind: syntax, at: {from: 2002},
*>    conflict: "the class and its property have one externalized name; the rule does not say which of the two is wrong",
*>    why: "both names are in one source unit, and the text says that they shall not name two kinds of entity"}
*> control: two_external_names_for_a_class_and_a_property
*> source-format: free
*>---
*> §2023:8.3.2.2, §2014:8.3.1.1.1 and §2002:8.3.1.1.1: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> Property-names are externalized (§2023:8.3.2.2 p6 item 1), and so are the names of classes. The class S24PCL is externalized as
*> SHAREDPROP, which is the name of its property too: two kinds of entity in one source unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PMN.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
END PROGRAM S24PMN.
IDENTIFICATION DIVISION.
CLASS-ID. S24PCL AS "SHAREDPROP" INHERITS FROM BASE.  *> <<
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SHAREDPROP PIC X VALUE "V" PROPERTY.  *> <<
PROCEDURE DIVISION.
END OBJECT.
END CLASS S24PCL.
