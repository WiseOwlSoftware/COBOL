*>--- conformance-case
*> id: function-omitted-before-an-intrinsic-the-repository-does-not-name-control
*> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of function-omitted-before-an-intrinsic-the-repository-does-not-name:
*> the word FUNCTION stands before UPPER-CASE.
IDENTIFICATION DIVISION.
PROGRAM-ID. RONEFNC.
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
    MOVE FUNCTION UPPER-CASE("ab") TO WS-R.
    DISPLAY WS-R.
    STOP RUN.
