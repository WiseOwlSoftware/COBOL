*>--- conformance-case
*> id: options-initialize-fill-literal-national-hex
*> rules: [SR-11.9.10.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb152-options-initialize-fill-literal-not-hex-control
*> source-format: free
*>---
*> §2023:11.9.10.3 SR1: "Literal-1 shall specify a one-byte hexadecimal-alphanumeric literal." NX"0051" is a
*> hexadecimal-national literal of one character. The control has X"5A". Fails if any hexadecimal literal of one character
*> is accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIFILLNX.
OPTIONS.
    INITIALIZE ALL TO NX"0051". *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE".
    STOP RUN.
