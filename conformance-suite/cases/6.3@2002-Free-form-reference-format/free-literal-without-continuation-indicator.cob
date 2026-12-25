*>--- conformance-case
*> id: free-literal-without-continuation-indicator
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free-literal-complete-on-its-line-control
*> source-format: free
*>---
*> §2002:6.3.1: "When such a literal is incomplete at the end of a line,
*> the incomplete portion of the literal shall be terminated by a
*> floating continuation indicator". The literal of the marked line is
*> incomplete at the end of the line, without an indicator; the next
*> line begins with the quotation symbol as a continuation line does.
*> The mark is characters of the literal, for nothing has ended it.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRNOIND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-A PIC X(12) VALUE
    "ABC *> <<
    "DEF".
PROCEDURE DIVISION.
    DISPLAY W-A.
    STOP RUN.
