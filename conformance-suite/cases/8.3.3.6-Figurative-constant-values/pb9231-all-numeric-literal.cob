*>--- conformance-case
*> id: pb9231-all-numeric-literal
*> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2, 2002-SR-8.3.1.2.5.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: all-literal-of-an-alphanumeric-literal
*> source-format: free
*>---
*> §2023:8.3.3.6.3 SR2, §2014:8.3.1.2.5.2 SR2, §2002:8.3.1.2.5.2 SR2: "Literal-1 shall be an alphanumeric, boolean, or
*> national literal".
*> The marked statement has the numeric literal 1 for literal-1 of ALL literal-1.
*> Fails if a compiler accepts it, as one that takes the digits as characters does.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9231N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AR PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL 1 TO AR. *> <<
    DISPLAY AR.
    STOP RUN.
