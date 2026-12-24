*>--- conformance-case
*> id: pb1359-floating-continuation-inline-comment
*> rules: [SR-6.4.4.3-p1, SR-6.2.3.2-2, 2014-SR-6.2.2.1-2,
*>    2014-SR-6.4.3.2-p1, 2002-SR-6.3.3.2-p1, 2002-SR-6.1.2.1-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_form_floating_continuation
*> source-format: free
*>---
*> §2023:6.4.4.3: "An inline comment may be written on any line of
*> a compilation group except on a line that contains a floating
*> literal continuation indicator." The mark of the line is that
*> comment.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREECONT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "AB"- *> <<
    "CD".
01 Y PIC X(4) VALUE "EF"-
    "GH".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    DISPLAY Y
    STOP RUN.
