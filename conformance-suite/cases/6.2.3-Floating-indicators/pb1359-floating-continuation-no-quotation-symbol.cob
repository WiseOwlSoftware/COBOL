*>--- conformance-case
*> id: pb1359-floating-continuation-no-quotation-symbol
*> rules: [SR-6.4.2-p2, SR-6.2.3.2-6, 2014-SR-6.2.2.1-6,
*>    2014-SR-6.4.1-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_form_floating_continuation
*> source-format: free
*>---
*> §2023:6.4.2: "The first nonblank character on the continuation
*> line shall be a quotation symbol matching the quotation symbol
*> used in the opening delimiter". The marked line has the other
*> symbol.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREECONT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "AB"-
    "CD".
01 Y PIC X(4) VALUE "EF"-
    'GH'. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    DISPLAY Y
    STOP RUN.
