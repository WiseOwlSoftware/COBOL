*>--- conformance-case
*> id: inherited-file-name-not-visible
*> rules: [2002-GR-9.3.9-p2, 2014-GR-9.3.9-p2, GR-9.3.9-p2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the statement refers to a name that the class does not see"}
*> control: inherited-file-name-not-visible-control
*> source-format: free
*>---
*> §2023:9.3.9 p2 (§2014:9.3.9 p2, §2002:9.3.9 p2): "Names and attributes of inherited data items are not visible in the
*> inheriting class", and the subclass inherits the file definitions "in the same way as the data definitions, subject to
*> the same provisions". F1 is a file of the superclass; a method of the subclass, whose own file is F2, names F1.
*> Fails if the file-names of the superclass are visible in the subclass and only its data-names are not.
IDENTIFICATION DIVISION.
CLASS-ID. INHFB.
IDENTIFICATION DIVISION.
OBJECT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "inhfb.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
END OBJECT.
END CLASS INHFB.
IDENTIFICATION DIVISION.
CLASS-ID. INHFS INHERITS FROM INHFB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS INHFB.
IDENTIFICATION DIVISION.
OBJECT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F2 ASSIGN TO "inhfs.dat".
DATA DIVISION.
FILE SECTION.
FD F2.
01 R2 PIC X(4).
PROCEDURE DIVISION.
METHOD-ID. OPEN-IT.
PROCEDURE DIVISION.
    OPEN INPUT F1. *> <<
END METHOD OPEN-IT.
END OBJECT.
END CLASS INHFS.
IDENTIFICATION DIVISION.
PROGRAM-ID. INHFM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "TRANSLATED"
    STOP RUN.
END PROGRAM INHFM.
