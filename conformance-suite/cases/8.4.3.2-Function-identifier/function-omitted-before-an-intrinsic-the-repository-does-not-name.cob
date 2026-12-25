*>--- conformance-case
*> id: function-omitted-before-an-intrinsic-the-repository-does-not-name
*> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: function-omitted-before-an-intrinsic-the-repository-does-not-name-control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR2: the word FUNCTION may be omitted if
*> intrinsic-function-name-1 or the ALL phrase is specified in the
*> REPOSITORY paragraph; "otherwise the word FUNCTION is required".
*> The paragraph names REVERSE, and the marked line omits the word before
*> UPPER-CASE.
*> Fails if one INTRINSIC specifier frees every intrinsic function.
IDENTIFICATION DIVISION.
PROGRAM-ID. RONEFN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION REVERSE INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-R PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE REVERSE("ba") TO WS-R.
    DISPLAY WS-R.
    MOVE UPPER-CASE("ab") TO WS-R. *> <<
    DISPLAY WS-R.
    STOP RUN.
