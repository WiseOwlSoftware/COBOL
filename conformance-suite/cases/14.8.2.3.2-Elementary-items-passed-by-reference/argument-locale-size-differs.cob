*>--- conformance-case
*> id: argument-locale-size-differs
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: argument_locale_same
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a program called with the NESTED phrase the formal
*> parameter and the argument passed by reference "shall have the same" BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN
*> and USAGE clauses.
*> Locale specifications match only if "both specify the same SIZE phrase in the LOCALE phrase of the PICTURE
*> clause". The program that has the statement is not called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSDX6M.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ALSDX6M.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSDX6C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(5).99 LOCALE SIZE 20.
PROCEDURE DIVISION.
P1.
    CALL "ALSDX6S" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSDX6S.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(5).99 LOCALE SIZE 21.
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM ALSDX6S.
END PROGRAM ALSDX6C.
