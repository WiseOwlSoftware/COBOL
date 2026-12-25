*>--- conformance-case
*> id: argument-justified-on-the-argument-alone
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: argument_clauses_are_the_same
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a program called with the NESTED phrase the formal
*> parameter and the argument passed by reference "shall have the same" BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN
*> and USAGE clauses.
*> The argument has the JUSTIFIED clause and the formal parameter has not. The program that has the statement is
*> not called. Fails if the marked line is accepted in silence, as by a compiler that looks only for the clauses
*> of the formal parameter in the argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. AJAX8M.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM AJAX8M.
IDENTIFICATION DIVISION.
PROGRAM-ID. AJAX8C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) JUSTIFIED RIGHT.
PROCEDURE DIVISION.
P1.
    CALL "AJAX8S" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. AJAX8S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4).
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM AJAX8S.
END PROGRAM AJAX8C.
