*>--- conformance-case
*> id: numeric-formal-of-a-method-by-content-of-an-alphanumeric-item
*> rules: [GR-14.8.2.3.3-L2.2, 2014-SR-14.8.1.2.2-L2.2, 2002-SR-14.7.1.2.2-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: numeric_formal_of_a_method_by_content_of_a_numeric_item
*> source-format: free
*>---
*> §2023:14.8.2.3.3 2) a) (§2014:14.8.1.2.2, §2002:14.7.1.2.2), of an activated element that is a method: "If the formal
*> parameter is numeric, the conformance rules are the same as for a COMPUTE statement with the argument as the sending
*> operand and the corresponding formal parameter as the receiving operand."
*> The argument is alphanumeric: an arithmetic expression has no such operand, although a MOVE statement would convert it.
*> Fails if a compiler applies the rules of MOVE to a numeric formal parameter of a method.
IDENTIFICATION DIVISION.
CLASS-ID. NFMALK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. TAKE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(3).
PROCEDURE DIVISION USING L.
P1.
    IF L = 12 DISPLAY "TWELVE" ELSE DISPLAY "ANOTHER" END-IF
    GOBACK.
END METHOD TAKE.
END FACTORY.
END CLASS NFMALK.
IDENTIFICATION DIVISION.
PROGRAM-ID. NFMALM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS NFMALK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "012".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE NFMALK "TAKE" USING BY CONTENT X3 *> <<
    STOP RUN.
END PROGRAM NFMALM.
