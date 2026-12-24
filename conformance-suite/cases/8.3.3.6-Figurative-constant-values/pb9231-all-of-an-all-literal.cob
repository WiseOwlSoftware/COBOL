*>--- conformance-case
*> id: pb9231-all-of-an-all-literal
*> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2, 2002-SR-8.3.1.2.5.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: all-literal-of-an-alphanumeric-literal
*> source-format: free
*>---
*> §2023:8.3.3.6.3 SR2, §2014:8.3.1.2.5.2 SR2: "The literal shall be neither a figurative constant nor a zero-length
*> literal"; §2002:8.3.1.2.5.2 SR2: "The literal shall not be a figurative constant."
*> ALL "A" is a figurative constant itself, and the marked statement has it for literal-1 of another ALL literal-1.
*> Fails if a compiler accepts the word ALL twice.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9231N2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AR PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL ALL "A" TO AR. *> <<
    DISPLAY AR.
    STOP RUN.
