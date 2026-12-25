*>--- conformance-case
*> id: exit-function-raising-universal-reference
*> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
*>    2014-SR-14.9.17.2-4]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: exit-function-raising-universal-reference-ok
*> source-format: free
*>---
*> §2014:14.9.13.2 SR5 d) (§2002:14.8.13.2 SR5), under the heading FORMATS 2, 3, AND 4: "Identifier-1 shall not
*> be a universal object reference." The statement is of format 4 and U is one. The control's U names the class
*> that the header has.
*> A compiler that has the rule for EXIT PROGRAM alone accepts the marked line. Fails if it is accepted in silence.
IDENTIFICATION DIVISION.
CLASS-ID. A26XUK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS A26XUK.
IDENTIFICATION DIVISION.
FUNCTION-ID. A26XUF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS A26XUK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X VALUE "N".
01 U USAGE OBJECT REFERENCE.
LINKAGE SECTION.
01 R PIC X(2).
PROCEDURE DIVISION RETURNING R RAISING A26XUK.
F-P.
    MOVE "OK" TO R
    IF W = "Y"
        EXIT FUNCTION RAISING U *> <<
    END-IF.
END FUNCTION A26XUF.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26XUM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION A26XUF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC X(2).
PROCEDURE DIVISION.
M-P.
    MOVE FUNCTION A26XUF TO E
    DISPLAY E
    GOBACK.
END PROGRAM A26XUM.
