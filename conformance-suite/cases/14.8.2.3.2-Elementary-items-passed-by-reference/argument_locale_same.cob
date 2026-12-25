*>--- conformance-case
*> id: argument_locale_same
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): for a program called with the NESTED phrase the formal
*> parameter and the argument passed by reference "shall have the same" BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN
*> and USAGE clauses. Locale specifications match if both specify the same SIZE phrase and no locale-name.
*> The control of argument-locale-size-differs: the size is 20 on both sides.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSXM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ALSXM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSXC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(5).99 LOCALE SIZE 20.
PROCEDURE DIVISION.
P1.
    CALL "ALSXS" AS NESTED USING A
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALSXS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(5).99 LOCALE SIZE 20.
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM ALSXS.
END PROGRAM ALSXC.
