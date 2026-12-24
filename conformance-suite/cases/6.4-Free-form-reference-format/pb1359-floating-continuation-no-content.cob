*>--- conformance-case
*> id: pb1359-floating-continuation-no-content
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_form_floating_continuation
*> source-format: free
*>---
*> §2023:6.4.2: "At least one alphanumeric character, national
*> character, or hexadecimal digit of the literal content shall be
*> specified on the continued line and on each continuation line."
*> The marked line has none.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREECONT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "AB"-
    "CD".
01 Y PIC X(4) VALUE "EF"-
    "". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    DISPLAY Y
    STOP RUN.
