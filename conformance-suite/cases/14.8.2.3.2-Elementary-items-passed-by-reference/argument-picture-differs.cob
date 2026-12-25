*>--- conformance-case
*> id: argument-picture-differs
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2, SR-14.8.2.1-p2,
*>    2002-SR-14.7.1-p2, 2014-SR-14.8.1-p2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: argument_clauses_are_the_same
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a program called with the NESTED phrase the formal
*> parameter and the argument passed by reference "shall have the same" BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN
*> and USAGE clauses.
*> The PICTURE clauses differ. The program that has the statement is not called. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. APDX6M.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM APDX6M.
IDENTIFICATION DIVISION.
PROGRAM-ID. APDX6C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
P1.
    CALL "APDX6S" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. APDX6S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(3).
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM APDX6S.
END PROGRAM APDX6C.
