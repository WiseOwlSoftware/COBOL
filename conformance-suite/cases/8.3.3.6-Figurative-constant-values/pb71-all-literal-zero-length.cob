*>--- conformance-case
*> id: pb71-all-literal-zero-length
*> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: all-literal-of-an-alphanumeric-literal
*> source-format: free
*>---
*> §2023:8.3.3.6.3 SR2, §2014:8.3.1.2.5.2 SR2: "The literal shall be neither a figurative constant nor a zero-length
*> literal."
*> The marked statement has a zero-length literal for literal-1 of ALL literal-1.
*> Fails if a compiler accepts it, whatever it then moves.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB71NZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AR PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL "" TO AR. *> <<
    DISPLAY AR.
    STOP RUN.
