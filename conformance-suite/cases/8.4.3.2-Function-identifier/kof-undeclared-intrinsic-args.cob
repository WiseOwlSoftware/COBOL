*>--- conformance-case
*> id: kof-undeclared-intrinsic-args
*> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: kof-undeclared-intrinsic-args-control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR2: the word FUNCTION may be omitted if
*> intrinsic-function-name-1 or the ALL phrase is specified in the
*> REPOSITORY paragraph; "otherwise the word FUNCTION is required".
*> The program has no REPOSITORY paragraph.
IDENTIFICATION DIVISION.
PROGRAM-ID. R22NEGA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-R PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE UPPER-CASE("ab") TO WS-R. *> <<
    DISPLAY WS-R.
    STOP RUN.
