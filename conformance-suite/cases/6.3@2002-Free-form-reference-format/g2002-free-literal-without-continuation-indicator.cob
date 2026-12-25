*>--- conformance-case
*> id: g2002-free-literal-without-continuation-indicator
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-free-literal-without-continuation-indicator-control
*> source-format: free
*>---
*> §2002:6.3.1 p2 - "the incomplete portion of the literal shall be terminated by a floating
*> continuation indicator": the marked line ends within the literal and has no indicator. The mark
*> is part of the literal there.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Y PIC X(4) VALUE "AB *> <<
    .
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY Y
    STOP RUN.
