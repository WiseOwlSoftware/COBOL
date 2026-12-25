*>--- conformance-case
*> id: argument-any-length-for-a-fixed-formal
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2,
*>    GR-14.8.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: argument_any_length_for_any_length
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): "If the argument is described with the ANY LENGTH
*> clause, the corresponding formal parameter shall be described with the ANY LENGTH clause."
*> The method OUTERM passes its ANY LENGTH item by reference to a formal parameter with the same PICTURE X and no ANY LENGTH clause. Fails if the marked
*> line is accepted in silence.
IDENTIFICATION DIVISION.
CLASS-ID. AAFFK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. OUTERM.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
P1.
    INVOKE SELF "INNERM" USING L *> <<
    DISPLAY "BACK".
END METHOD OUTERM.
IDENTIFICATION DIVISION.
METHOD-ID. INNERM.
DATA DIVISION.
LINKAGE SECTION.
01 I PIC X.
PROCEDURE DIVISION USING I.
P1.
    MOVE "WXYZ" TO I.
END METHOD INNERM.
END OBJECT.
END CLASS AAFFK.
IDENTIFICATION DIVISION.
PROGRAM-ID. AAFFM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS AAFFK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE AAFFK.
01 A PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
M-P.
    INVOKE AAFFK "NEW" RETURNING O
    INVOKE O "OUTERM" USING A
    DISPLAY "[" A "]"
    STOP RUN.
END PROGRAM AAFFM.
