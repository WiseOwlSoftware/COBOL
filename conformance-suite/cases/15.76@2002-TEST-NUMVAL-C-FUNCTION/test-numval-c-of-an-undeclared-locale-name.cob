*>--- conformance-case
*> id: test-numval-c-of-an-undeclared-locale-name
*> rules: [2002-AR-15.76.2-3]
*> flag: {kind: syntax, at: [2002],
*>    why: "The rule asks for a name that the SPECIAL-NAMES paragraph
*>    declares, so the source text alone shows that it is broken"}
*> control: test_numval_c_of_a_declared_locale_name_control
*> source-format: free
*>---
*> §2002:15.76.2 AR3: "locale-name-1 shall be associated with a locale in the
*> SPECIAL-NAMES paragraph." No clause of that paragraph gives L2.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNLOCNAM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(2).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-C("1" LOCALE L2) TO R *> <<
    MOVE R TO E
    DISPLAY "RESULT " E
    STOP RUN.
