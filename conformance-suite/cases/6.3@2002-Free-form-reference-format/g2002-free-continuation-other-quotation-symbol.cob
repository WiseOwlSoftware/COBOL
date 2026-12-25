*>--- conformance-case
*> id: g2002-free-continuation-other-quotation-symbol
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-free-continuation-other-quotation-symbol-control
*> source-format: free
*>---
*> §2002:6.3.1 p2 - "shall be a quotation symbol matching the quotation symbol used in the opening
*> delimiter": the opening delimiter is a quotation mark and the continuation line begins with an
*> apostrophe.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTOB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 0.
01 Y PIC X(4) VALUE "AB"-
    'CD". *> <<
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE X = 2
    IF X = 2 AND Y = "ABCD"
        DISPLAY "YES"
    END-IF
    STOP RUN.
