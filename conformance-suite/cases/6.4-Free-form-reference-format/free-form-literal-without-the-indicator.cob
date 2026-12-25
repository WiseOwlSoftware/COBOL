*>--- conformance-case
*> id: free-form-literal-without-the-indicator
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2, 2002-SR-6.3.1-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_form_floating_continuation
*> source-format: free
*>---
*> §2023:6.4.2 p2: "When such a literal is incomplete at the end of a line, the incomplete portion
*> of the literal shall be terminated by a floating continuation indicator". The literal of the
*> marked line has no closing delimiter and no indicator; what follows AB on its line stands inside
*> the literal and is no comment.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREECONT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "AB *> <<
    "CD".
01 Y PIC X(4) VALUE "EF"-
    "GH".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    DISPLAY Y
    STOP RUN.
