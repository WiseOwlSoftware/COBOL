*>--- conformance-case
*> id: free_form_floating_continuation
*> rules: [SR-6.4.2-p2, SR-6.2.3.2-6, 2014-SR-6.2.2.1-6,
*>    2014-SR-6.4.1-p2, SR-6.4.4.3-p1, SR-6.2.3.2-2,
*>    2014-SR-6.2.2.1-2, 2014-SR-6.4.3.2-p1, 2002-SR-6.3.3.2-p1,
*>    2002-SR-6.1.2.1-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.4.2 and §2023:6.4.4.3: the continuation line begins
*> with the quotation symbol of the literal, and no comment stands
*> on the line of the continuation indicator. The line that ends the
*> second literal has no such indicator, and an inline comment
*> stands on it. Fails if the comment is refused on every line of
*> a continued literal, or taken into the literal.
*> The control of
*> pb1359-floating-continuation-no-quotation-symbol,
*> pb1359-floating-continuation-no-content,
*> pb1359-floating-continuation-inline-comment.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREECONT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "AB"-
    "CD".
01 Y PIC X(4) VALUE "EF"-
    "GH". *> THE CLOSING LINE
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    DISPLAY Y
    STOP RUN.
