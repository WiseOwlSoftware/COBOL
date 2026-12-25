*>--- conformance-case
*> id: argument-sign-differs
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: argument_clauses_are_the_same
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a program called with the NESTED phrase the formal
*> parameter and the argument passed by reference "shall have the same" BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN
*> and USAGE clauses.
*> The SIGN clauses differ. The program that has the statement is not called. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. ASDX0M.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ASDX0M.
IDENTIFICATION DIVISION.
PROGRAM-ID. ASDX0C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S9(4) VALUE 1 SIGN TRAILING SEPARATE.
PROCEDURE DIVISION.
P1.
    CALL "ASDX0S" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. ASDX0S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC S9(4) SIGN LEADING SEPARATE.
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM ASDX0S.
END PROGRAM ASDX0C.
