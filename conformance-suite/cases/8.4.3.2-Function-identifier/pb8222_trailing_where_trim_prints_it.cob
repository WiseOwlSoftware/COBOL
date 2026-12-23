*>--- conformance-case
*> id: pb8222_trailing_where_trim_prints_it
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8222. The control of pb8222-phrase-word-of-another-function: the same argument without the word in REVERSE, and the
*> word in TRIM, whose format prints it. X is 12.5 and five spaces, so REVERSE gives five spaces and 5.21, and TRIM TRAILING gives
*> 12.5.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8222B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(X) TO S
    DISPLAY "[" S "]"
    DISPLAY "[" FUNCTION TRIM(X TRAILING) "]"
    STOP RUN.
